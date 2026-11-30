import 'dart:async';

import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';

import '../database/app_database.dart';
import '../models/game_result_data.dart';
import 'sync_contracts.dart';
import 'sync_scheduler.dart';

/// Drains the durable local outbox. Local Drift rows remain the source of truth.
class SupabaseSyncService with WidgetsBindingObserver {
  SupabaseSyncService(
    this._database,
    this._identity,
    this._remote, {
    Connectivity? connectivity,
    this.connectivityChanges,
    DateTime Function()? now,
  }) : _connectivity = connectivity ?? Connectivity(),
       _now = now ?? DateTime.now;

  final AppDatabase _database;
  final SyncIdentityProvider _identity;
  final SyncRemoteGateway _remote;
  final Connectivity _connectivity;
  final Stream<List<ConnectivityResult>>? connectivityChanges;
  final DateTime Function() _now;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _retryTimer;
  Future<void>? _running;
  late final Future<void> Function({bool force}) _scheduledSync = syncPending;
  bool _started = false;
  bool _rerunRequested = false;
  bool _rerunForceRequested = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    SyncScheduler.register(_scheduledSync);
    _connectivitySubscription =
        (connectivityChanges ?? _connectivity.onConnectivityChanged).listen((
          results,
        ) {
          if (results.any((result) => result != ConnectivityResult.none)) {
            unawaited(syncPending(force: true));
          }
        });
    unawaited(syncPending());
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    SyncScheduler.unregister(_scheduledSync);
    _retryTimer?.cancel();
    _retryTimer = null;
    await _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(syncPending(force: true));
    }
  }

  Future<void> syncPending({bool force = false}) {
    final active = _running;
    if (active != null) {
      _rerunRequested = true;
      _rerunForceRequested |= force;
      return active;
    }
    final run = _drain(force: force);
    _running = run;
    return run.whenComplete(() {
      if (identical(_running, run)) _running = null;
      if (_rerunRequested) {
        final forceRerun = _rerunForceRequested;
        _rerunRequested = false;
        _rerunForceRequested = false;
        unawaited(syncPending(force: forceRerun));
      } else {
        unawaited(_scheduleNextRetry());
      }
    });
  }

  Future<void> _drain({required bool force}) async {
    final queue = await (_database.select(
      _database.syncQueue,
    )..orderBy([(row) => OrderingTerm.asc(row.enqueuedAt)])).get();
    for (final item in queue) {
      if (!force &&
          item.nextAttemptAt != null &&
          item.nextAttemptAt!.isAfter(_now())) {
        continue;
      }
      try {
        await _syncOne(item);
        await (_database.delete(
          _database.syncQueue,
        )..where((row) => row.eventId.equals(item.eventId))).go();
      } catch (error) {
        await _recordFailure(item, _safeErrorCode(error));
      }
    }
  }

  Future<void> _syncOne(SyncQueueData item) async {
    final authUserId = await _identity.requireAnonymousUserId();
    final localStudent = await (_database.select(
      _database.students,
    )..where((row) => row.id.equals(item.localStudentId))).getSingleOrNull();
    if (localStudent == null) throw const SyncFailure('local_student_missing');
    await _validateSourceOwnership(item);

    final existingBinding =
        await (_database.select(_database.students)
              ..where((row) => row.remoteAuthUserId.equals(authUserId)))
            .getSingleOrNull();
    if (existingBinding != null && existingBinding.id != localStudent.id) {
      throw const SyncFailure('auth_session_bound_to_other_local_student');
    }

    final identity = await _remote.resolveOwnStudent(authUserId);
    if (identity == null) throw const SyncFailure('remote_student_not_linked');
    if (identity.authUserId != authUserId) {
      throw const SyncFailure('remote_student_identity_mismatch');
    }
    // Do not overwrite a local mapping that already belongs to another auth
    // identity. This prevents queued records crossing installations/accounts.
    if (localStudent.remoteAuthUserId != null &&
        localStudent.remoteAuthUserId != authUserId) {
      throw const SyncFailure('local_student_bound_to_other_session');
    }
    await (_database.update(
      _database.students,
    )..where((row) => row.id.equals(localStudent.id))).write(
      StudentsCompanion(
        remoteStudentId: Value(identity.studentId),
        remoteAuthUserId: Value(authUserId),
      ),
    );

    switch (item.eventType) {
      case 'emotion':
        await _syncEmotion(item, identity.studentId);
      case 'game':
        await _syncGame(item, identity.studentId);
      default:
        throw const SyncFailure('unsupported_event_type');
    }
  }

  Future<void> _validateSourceOwnership(SyncQueueData item) async {
    switch (item.eventType) {
      case 'emotion':
        final row =
            await (_database.select(_database.emotionRecords)
                  ..where((record) => record.id.equals(item.sourceRecordId)))
                .getSingleOrNull();
        if (row == null || row.studentId != item.localStudentId) {
          throw const SyncFailure('emotion_record_missing_or_mismatched');
        }
      case 'game':
        final row =
            await (_database.select(_database.gameResults)
                  ..where((result) => result.id.equals(item.sourceRecordId)))
                .getSingleOrNull();
        if (row == null || row.studentId != item.localStudentId) {
          throw const SyncFailure('game_result_missing_or_mismatched');
        }
      default:
        throw const SyncFailure('unsupported_event_type');
    }
  }

  Future<void> _syncEmotion(SyncQueueData item, String remoteStudentId) async {
    final record = await (_database.select(
      _database.emotionRecords,
    )..where((row) => row.id.equals(item.sourceRecordId))).getSingleOrNull();
    if (record == null || record.studentId != item.localStudentId) {
      throw const SyncFailure('emotion_record_missing_or_mismatched');
    }
    final emotion = await (_database.select(
      _database.emotions,
    )..where((row) => row.id.equals(record.emotionId))).getSingleOrNull();
    if (emotion == null) throw const SyncFailure('emotion_missing');
    final explanation = record.notes?.trim();
    await _remote.insertEmotionEventIfAbsent({
      'id': item.eventId,
      'student_id': remoteStudentId,
      'emotion_name': emotion.name,
      'recorded_at': record.recordDate.toUtc().toIso8601String(),
      'explanation': explanation == null || explanation.isEmpty
          ? null
          : explanation,
    });
  }

  Future<void> _syncGame(SyncQueueData item, String remoteStudentId) async {
    final result = await (_database.select(
      _database.gameResults,
    )..where((row) => row.id.equals(item.sourceRecordId))).getSingleOrNull();
    if (result == null || result.studentId != item.localStudentId) {
      throw const SyncFailure('game_result_missing_or_mismatched');
    }
    final game = await (_database.select(
      _database.games,
    )..where((row) => row.id.equals(result.gameId))).getSingleOrNull();
    if (game == null) throw const SyncFailure('game_missing');
    await _remote.insertGameEventIfAbsent({
      'id': item.eventId,
      'student_id': remoteStudentId,
      'game_name': game.name,
      'completed_at': result.completedAt.toUtc().toIso8601String(),
      'score': result.score,
      'result_data': result.resultData == null
          ? null
          : GameResultData.fromJson(jsonDecode(result.resultData!)).toJson(),
    });
  }

  Future<void> _recordFailure(SyncQueueData item, String code) async {
    final attempts = item.attemptCount + 1;
    final seconds = (5 * (1 << (attempts - 1).clamp(0, 10))).clamp(5, 3600);
    await (_database.update(
      _database.syncQueue,
    )..where((row) => row.eventId.equals(item.eventId))).write(
      SyncQueueCompanion(
        attemptCount: Value(attempts),
        nextAttemptAt: Value(_now().add(Duration(seconds: seconds))),
        lastErrorCode: Value(code),
      ),
    );
  }

  String _safeErrorCode(Object error) {
    if (error is SyncFailure) return error.code;
    // Do not persist raw SDK errors: they can contain request details.
    return 'remote_sync_failed';
  }

  Future<void> _scheduleNextRetry() async {
    _retryTimer?.cancel();
    final scheduled =
        await (_database.select(_database.syncQueue)
              ..where((row) => row.nextAttemptAt.isNotNull())
              ..orderBy([(row) => OrderingTerm.asc(row.nextAttemptAt)]))
            .get();
    final next = scheduled.isEmpty ? null : scheduled.first;
    final retryAt = next?.nextAttemptAt;
    if (retryAt == null || !_started) return;
    final delay = retryAt.difference(_now());
    _retryTimer = Timer(delay.isNegative ? Duration.zero : delay, () {
      unawaited(syncPending());
    });
  }
}
