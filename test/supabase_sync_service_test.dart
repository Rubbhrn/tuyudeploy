import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tuyu/core/database/app_database.dart';
import 'package:tuyu/core/models/game_result_data.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/services/storage_service.dart';
import 'package:tuyu/core/services/supabase_session_service.dart';
import 'package:tuyu/core/services/supabase_sync_service.dart';
import 'package:tuyu/core/services/sync_contracts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;
  late _Identity identity;
  late _Remote remote;
  late int studentId;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() async {
    database = AppDatabase(executor: NativeDatabase.memory());
    identity = _Identity();
    remote = _Remote();
    studentId = await database
        .into(database.students)
        .insert(
          StudentsCompanion.insert(
            name: 'Alumno ficticio',
            schoolStage: 'lower',
          ),
        );
  });
  tearDown(() => database.close());

  test('serializes supported educational result contracts', () {
    const correctAnswers = CorrectAnswersResult(correct: 2, total: 3);
    expect(correctAnswers.toJson(), {
      'kind': 'correct_answers',
      'correct': 2,
      'total': 3,
    });
    expect(
      GameResultData.fromJson(correctAnswers.toJson()).toJson(),
      correctAnswers.toJson(),
    );

    for (final outcome in GameOutcome.values) {
      final result = OutcomeGameResult(outcome);
      expect(result.toJson(), {'kind': 'outcome', 'value': outcome.name});
      expect(
        GameResultData.fromJson(result.toJson()).toJson(),
        result.toJson(),
      );
    }
    expect(
      () => GameResultData.fromJson({'kind': 'outcome', 'value': 'unknown'}),
      throwsFormatException,
    );
  });

  test(
    'concrete gateway sends insert-only idempotent PostgREST requests',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'https://example.supabase.co',
        'test-publishable-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response('', 201, request: request);
        }),
      );
      final gateway = SupabaseSyncRemoteGateway(client);
      const event = {
        'id': 'd2df099b-1f35-4ab0-a4ba-9f680c7610ea',
        'student_id': '3d01052b-2e62-4768-8f69-3de6e53b2487',
        'emotion_name': 'Calma',
        'recorded_at': '2026-11-18T10:00:00.000Z',
        'explanation': null,
      };

      try {
        await gateway.insertEmotionEventIfAbsent(event);
        await gateway.insertEmotionEventIfAbsent(event);

        expect(requests, hasLength(2));
        for (final request in requests) {
          expect(request.method, 'POST');
          expect(request.url.path, '/rest/v1/emotion_events');
          expect(request.url.queryParameters['on_conflict'], 'id');
          expect(request.headers['prefer'], 'resolution=ignore-duplicates');
          expect(
            request.headers['prefer'],
            isNot(contains('merge-duplicates')),
          );
          expect(request.body, jsonEncode(event));
        }
        expect(requests[0].body, requests[1].body);
      } finally {
        await client.dispose();
      }
    },
  );

  test('game result retries use INSERT-only conflict handling', () async {
    final requests = <http.Request>[];
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-publishable-key',
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response('', 201, request: request);
      }),
    );
    final gateway = SupabaseSyncRemoteGateway(client);
    const event = {
      'id': 'game-event-id',
      'student_id': 'remote-student',
      'game_name': 'Tres en raya',
      'completed_at': '2026-11-18T10:00:00.000Z',
      'score': null,
      'result_data': {'kind': 'outcome', 'value': 'win'},
    };

    try {
      await gateway.insertGameEventIfAbsent(event);
      await gateway.insertGameEventIfAbsent(event);
      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/game_events');
        expect(request.url.queryParameters['on_conflict'], 'id');
        expect(request.headers['prefer'], 'resolution=ignore-duplicates');
        expect(request.headers['prefer'], isNot(contains('merge-duplicates')));
        expect(jsonDecode(request.body), event);
      }
    } finally {
      await client.dispose();
    }
  });

  test('concrete gateway maps PostgreSQL permission denial safely', () async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-publishable-key',
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': '42501',
            'message': 'permission denied by row-level security policy',
            'details': null,
            'hint': null,
          }),
          403,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    final gateway = SupabaseSyncRemoteGateway(client);
    try {
      await expectLater(
        gateway.insertEmotionEventIfAbsent(const {
          'id': 'd2df099b-1f35-4ab0-a4ba-9f680c7610ea',
          'student_id': '3d01052b-2e62-4768-8f69-3de6e53b2487',
          'emotion_name': 'Calma',
          'recorded_at': '2026-11-18T10:00:00.000Z',
          'explanation': null,
        }),
        throwsA(
          isA<SyncFailure>().having(
            (failure) => failure.code,
            'code',
            'remote_permission_denied',
          ),
        ),
      );
    } finally {
      await client.dispose();
    }
  });

  test(
    'sends only report fields and represents an empty note as null',
    () async {
      final emotionId = await database
          .into(database.emotions)
          .insert(EmotionsCompanion.insert(name: 'Alegría', displayOrder: 1));
      final recordId = await database
          .into(database.emotionRecords)
          .insert(
            EmotionRecordsCompanion.insert(
              studentId: studentId,
              emotionId: emotionId,
              notes: const Value('   '),
              stickers: const Value('[1,2]'),
            ),
          );
      await database
          .into(database.emotionAnswers)
          .insert(
            EmotionAnswersCompanion.insert(
              emotionRecordId: recordId,
              question: 'Pregunta privada',
              answer: 'Respuesta privada',
              answerOrder: 0,
            ),
          );
      await _enqueue(
        database,
        'event-emotion',
        'emotion',
        recordId,
        student: studentId,
      );

      await _sync(database, identity, remote).syncPending();

      expect(remote.emotions.single['id'], 'event-emotion');
      expect(remote.emotions.single['student_id'], 'remote-student');
      expect(remote.emotions.single['emotion_name'], 'Alegría');
      expect(remote.emotions.single['recorded_at'], isA<String>());
      expect(remote.emotions.single['explanation'], null);
      expect(remote.emotions.single.keys, {
        'id',
        'student_id',
        'emotion_name',
        'recorded_at',
        'explanation',
      });
      expect(remote.games, isEmpty);
      expect(await database.select(database.syncQueue).get(), isEmpty);
    },
  );

  test('sends game name, date and score without rewards', () async {
    final gameId = await database
        .into(database.games)
        .insert(GamesCompanion.insert(name: 'Memoria'));
    final resultId = await database
        .into(database.gameResults)
        .insert(
          GameResultsCompanion.insert(
            studentId: studentId,
            gameId: gameId,
            score: const Value(8),
            starsEarned: const Value(20),
            experienceEarned: const Value(50),
            resultData: Value(
              jsonEncode(
                const CorrectAnswersResult(correct: 3, total: 5).toJson(),
              ),
            ),
          ),
        );
    await _enqueue(
      database,
      'event-game',
      'game',
      resultId,
      student: studentId,
    );

    await _sync(database, identity, remote).syncPending();

    expect(remote.games.single['game_name'], 'Memoria');
    expect(remote.games.single['score'], 8);
    expect(remote.games.single['result_data'], {
      'kind': 'correct_answers',
      'correct': 3,
      'total': 5,
    });
    expect(remote.games.single.keys, {
      'id',
      'student_id',
      'game_name',
      'completed_at',
      'score',
      'result_data',
    });
  });

  test(
    'local emotion registration enqueues and syncs only its report fields',
    () async {
      final storage = StorageService(database: database);
      final game = _gameState();
      await storage.persistEmotionRecord(
        game,
        0,
        answers: const [('Pregunta', 'Respuesta privada')],
        notes: '  Hoy estoy bien  ',
        stickers: const [2],
      );
      final localRecord = await database
          .select(database.emotionRecords)
          .getSingle();
      expect(localRecord.notes, 'Hoy estoy bien');
      expect(
        await database.select(database.emotionAnswers).get(),
        hasLength(1),
      );
      expect(await database.select(database.syncQueue).get(), hasLength(1));

      await _sync(database, identity, remote).syncPending();

      expect(remote.emotions.single['explanation'], 'Hoy estoy bien');
      expect(remote.emotions.single.keys, {
        'id',
        'student_id',
        'emotion_name',
        'recorded_at',
        'explanation',
      });
      expect(await database.select(database.syncQueue).get(), isEmpty);
    },
  );

  test(
    'local completed-game registration enqueues and syncs without rewards',
    () async {
      final storage = StorageService(database: database);
      await storage.persistActivity(
        _gameState(),
        'mirror',
        starsEarned: 7,
        experienceEarned: 13,
        resultData: const CorrectAnswersResult(correct: 4, total: 5),
      );
      final localResult = await database
          .select(database.gameResults)
          .getSingle();
      expect(localResult.starsEarned, 7);
      expect(localResult.experienceEarned, 13);
      expect(jsonDecode(localResult.resultData!), {
        'kind': 'correct_answers',
        'correct': 4,
        'total': 5,
      });
      expect(await database.select(database.syncQueue).get(), hasLength(1));

      await _sync(database, identity, remote).syncPending();

      expect(remote.games.single['game_name'], 'Espejo de expresiones');
      expect(remote.games.single['score'], null);
      expect(remote.games.single['result_data'], {
        'kind': 'correct_answers',
        'correct': 4,
        'total': 5,
      });
      expect(remote.games.single.keys, {
        'id',
        'student_id',
        'game_name',
        'completed_at',
        'score',
        'result_data',
      });
    },
  );

  test('stores and syncs categorical outcomes without reward data', () async {
    final storage = StorageService(database: database);
    await storage.persistActivity(
      _gameState(),
      'tictactoe',
      starsEarned: 0,
      experienceEarned: 0,
      resultData: const OutcomeGameResult(GameOutcome.draw),
    );

    final localResult = await database.select(database.gameResults).getSingle();
    expect(jsonDecode(localResult.resultData!), {
      'kind': 'outcome',
      'value': 'draw',
    });

    await _sync(database, identity, remote).syncPending();

    expect(remote.games.single['game_name'], 'Tres en raya');
    expect(remote.games.single['result_data'], {
      'kind': 'outcome',
      'value': 'draw',
    });
    expect(remote.games.single.keys, {
      'id',
      'student_id',
      'game_name',
      'completed_at',
      'score',
      'result_data',
    });
  });

  test('daily roulette ids resolve to the existing catalog game', () async {
    final storage = StorageService(database: database);
    await storage.persistActivity(
      _gameState(),
      'roulette-failed-2026-11-18',
      starsEarned: 0,
      experienceEarned: 0,
      resultData: const CorrectAnswersResult(correct: 1, total: 3),
    );
    final localResult = await database.select(database.gameResults).getSingle();
    final game = await (database.select(
      database.games,
    )..where((row) => row.id.equals(localResult.gameId))).getSingle();
    expect(game.name, contains('Desbloquea una nueva'));
  });

  test('keeps queue offline and drains it after a session returns', () async {
    final setup = await _emotion(database, studentId, 'offline-event');
    identity.missing = true;
    await _sync(database, identity, remote).syncPending();
    expect(await database.select(database.syncQueue).get(), hasLength(1));
    expect(remote.emotions, isEmpty);

    identity.missing = false;
    await _sync(database, identity, remote).syncPending(force: true);
    expect(remote.emotions.single['id'], setup.eventId);
    expect(await database.select(database.syncQueue).get(), isEmpty);
  });

  test('automatically retries when connectivity returns', () async {
    await _emotion(database, studentId, 'network-recovery-event');
    identity.missing = true;
    final changes = StreamController<List<ConnectivityResult>>.broadcast();
    final accepted = Completer<void>();
    remote.emotionAccepted = accepted;
    final service = SupabaseSyncService(
      database,
      identity,
      remote,
      connectivityChanges: changes.stream,
    );
    await service.start();
    await _waitUntil(() async {
      final queued = await database.select(database.syncQueue).getSingle();
      return queued.attemptCount == 1;
    });
    expect(await database.select(database.syncQueue).get(), hasLength(1));

    identity.missing = false;
    changes.add([ConnectivityResult.wifi]);
    await accepted.future.timeout(const Duration(seconds: 2));
    await _waitUntil(
      () async => (await database.select(database.syncQueue).get()).isEmpty,
    );
    expect(await database.select(database.syncQueue).get(), isEmpty);

    await service.stop();
    await changes.close();
  });

  test(
    'retries with the same event id after remote acceptance and a lost reply',
    () async {
      final setup = await _emotion(database, studentId, 'stable-event-id');
      remote.failAfterAcceptOnce = true;
      await _sync(database, identity, remote).syncPending();
      final first = (await database.select(database.syncQueue).getSingle());
      expect(first.eventId, setup.eventId);
      expect(first.attemptCount, 1);

      await _sync(database, identity, remote).syncPending(force: true);
      expect(remote.acceptedEmotionIds, {'stable-event-id'});
      expect(remote.emotionInsertAttempts, [
        'stable-event-id',
        'stable-event-id',
      ]);
      expect(await database.select(database.syncQueue).get(), isEmpty);
    },
  );

  test(
    'permission errors preserve the event and allow a later recovery',
    () async {
      final setup = await _emotion(database, studentId, 'permission-event');
      remote.nextEmotionFailure = const SyncFailure('remote_permission_denied');

      await _sync(database, identity, remote).syncPending();

      final pending = await database.select(database.syncQueue).getSingle();
      expect(pending.eventId, setup.eventId);
      expect(pending.attemptCount, 1);
      expect(pending.lastErrorCode, 'remote_permission_denied');
      expect(remote.acceptedEmotionIds, isEmpty);

      await _sync(database, identity, remote).syncPending(force: true);
      expect(remote.acceptedEmotionIds, {setup.eventId});
      expect(await database.select(database.syncQueue).get(), isEmpty);
    },
  );

  test('network failures preserve pending game events for retry', () async {
    final gameId = await database
        .into(database.games)
        .insert(GamesCompanion.insert(name: 'Memoria de red'));
    final resultId = await database
        .into(database.gameResults)
        .insert(
          GameResultsCompanion.insert(studentId: studentId, gameId: gameId),
        );
    await _enqueue(
      database,
      'network-event',
      'game',
      resultId,
      student: studentId,
    );
    remote.nextGameFailure = Exception('simulated network outage');

    await _sync(database, identity, remote).syncPending();

    final pending = await database.select(database.syncQueue).getSingle();
    expect(pending.eventId, 'network-event');
    expect(pending.lastErrorCode, 'remote_sync_failed');
    expect(remote.acceptedGameIds, isEmpty);

    await _sync(database, identity, remote).syncPending(force: true);
    expect(remote.acceptedGameIds, {'network-event'});
    expect(await database.select(database.syncQueue).get(), isEmpty);
  });

  test(
    'continues after one event fails and isolates mismatched students',
    () async {
      final emotionId = await database
          .into(database.emotions)
          .insert(EmotionsCompanion.insert(name: 'Calma', displayOrder: 2));
      final recordId = await database
          .into(database.emotionRecords)
          .insert(
            EmotionRecordsCompanion.insert(
              studentId: studentId,
              emotionId: emotionId,
            ),
          );
      final gameId = await database
          .into(database.games)
          .insert(GamesCompanion.insert(name: 'Laberinto'));
      final resultId = await database
          .into(database.gameResults)
          .insert(
            GameResultsCompanion.insert(studentId: studentId, gameId: gameId),
          );
      final otherStudent = await database
          .into(database.students)
          .insert(
            StudentsCompanion.insert(name: 'Otro alumno', schoolStage: 'upper'),
          );
      await _enqueue(
        database,
        'bad-game',
        'game',
        resultId,
        student: otherStudent,
      );
      await _enqueue(
        database,
        'good-emotion',
        'emotion',
        recordId,
        student: studentId,
      );

      await _sync(database, identity, remote).syncPending();

      expect(remote.emotions.single['id'], 'good-emotion');
      expect(remote.games, isEmpty);
      final remaining = await database.select(database.syncQueue).getSingle();
      expect(remaining.eventId, 'bad-game');
      expect(remaining.lastErrorCode, 'game_result_missing_or_mismatched');
    },
  );

  test(
    'keeps the durable event id and queue row after reopening Drift',
    () async {
      final directory = await Directory.systemTemp.createTemp('tuyu-sync-');
      final file = File(
        '${directory.path}${Platform.pathSeparator}queue.sqlite',
      );
      await database.close();
      database = AppDatabase(executor: NativeDatabase(file));
      studentId = await database
          .into(database.students)
          .insert(
            StudentsCompanion.insert(
              name: 'Alumno ficticio',
              schoolStage: 'lower',
            ),
          );
      await _emotion(database, studentId, 'recovered-event-id');
      await database.close();

      database = AppDatabase(executor: NativeDatabase(file));
      await _sync(database, identity, remote).syncPending();
      expect(remote.emotions.single['id'], 'recovered-event-id');
      expect(await database.select(database.syncQueue).get(), isEmpty);
      await database.close();
      await directory.delete(recursive: true);
    },
  );
}

SupabaseSyncService _sync(AppDatabase db, _Identity identity, _Remote remote) =>
    SupabaseSyncService(db, identity, remote);

GameState _gameState() => GameState(
  playerName: 'Alumno de prueba',
  avatarIdx: 0,
  mascotName: 'Cometa',
  grade: 'lower',
);

Future<void> _enqueue(
  AppDatabase db,
  String eventId,
  String type,
  int recordId, {
  required int student,
}) => db
    .into(db.syncQueue)
    .insert(
      SyncQueueCompanion.insert(
        eventId: eventId,
        localStudentId: student,
        eventType: type,
        sourceRecordId: recordId,
      ),
    );

Future<({String eventId, int recordId})> _emotion(
  AppDatabase db,
  int studentId,
  String eventId,
) async {
  final emotionId = await db
      .into(db.emotions)
      .insert(
        EmotionsCompanion.insert(name: 'Esperanza $eventId', displayOrder: 3),
      );
  final recordId = await db
      .into(db.emotionRecords)
      .insert(
        EmotionRecordsCompanion.insert(
          studentId: studentId,
          emotionId: emotionId,
        ),
      );
  await _enqueue(db, eventId, 'emotion', recordId, student: studentId);
  return (eventId: eventId, recordId: recordId);
}

class _Identity implements SyncIdentityProvider {
  bool missing = false;
  final Completer<void> missingAttempt = Completer<void>();

  @override
  Future<String> requireAnonymousUserId() async {
    if (missing) {
      if (!missingAttempt.isCompleted) missingAttempt.complete();
      throw const SyncFailure('anonymous_session_unavailable');
    }
    return 'auth-user';
  }
}

Future<void> _waitUntil(Future<bool> Function() condition) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    if (await condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  fail('Condition was not met within the test timeout.');
}

class _Remote implements SyncRemoteGateway {
  final List<Map<String, Object?>> emotions = [];
  final List<Map<String, Object?>> games = [];
  final Set<String> acceptedEmotionIds = {};
  final Set<String> acceptedGameIds = {};
  final List<String> emotionInsertAttempts = [];
  final List<String> gameInsertAttempts = [];
  Object? nextEmotionFailure;
  Object? nextGameFailure;
  bool failAfterAcceptOnce = false;
  Completer<void>? emotionAccepted;

  @override
  Future<RemoteStudentIdentity?> resolveOwnStudent(String authUserId) async =>
      RemoteStudentIdentity(
        studentId: 'remote-student',
        authUserId: authUserId,
      );

  @override
  Future<void> insertEmotionEventIfAbsent(Map<String, Object?> event) async {
    final id = event['id']! as String;
    emotionInsertAttempts.add(id);
    final failure = nextEmotionFailure;
    if (failure != null) {
      nextEmotionFailure = null;
      throw failure;
    }
    if (acceptedEmotionIds.add(id)) {
      emotions.add(event);
      final accepted = emotionAccepted;
      if (accepted != null && !accepted.isCompleted) accepted.complete();
    }
    if (failAfterAcceptOnce) {
      failAfterAcceptOnce = false;
      throw Exception('simulated lost response');
    }
  }

  @override
  Future<void> insertGameEventIfAbsent(Map<String, Object?> event) async {
    final id = event['id']! as String;
    gameInsertAttempts.add(id);
    final failure = nextGameFailure;
    if (failure != null) {
      nextGameFailure = null;
      throw failure;
    }
    if (acceptedGameIds.add(id)) games.add(event);
  }
}
