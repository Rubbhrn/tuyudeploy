import 'package:supabase_flutter/supabase_flutter.dart';

import 'sync_contracts.dart';
import 'sync_scheduler.dart';

/// Owns the optional Supabase client and the installation's anonymous session.
///
/// The project's public Publishable key is the default. Builds for other
/// environments can override it with
/// `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`. No service role key belongs
/// in this Flutter application. When the key is absent, local-only mode remains
/// available.
class SupabaseSessionService implements SyncIdentityProvider {
  SupabaseSessionService._();

  static const projectUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://lneujxdrmmncacarzddy.supabase.co',
  );
  // Public Publishable key; build-time defines still take precedence.
  static const _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_zlgOnO2btQL0SNBPRfQ8_A_KDinJAZf',
  );

  static SupabaseSessionService? _instance;
  static Future<void>? _initializing;
  Future<void>? _creatingAnonymousSession;

  static Future<SupabaseSessionService?> initialize() async {
    if (_publishableKey.trim().isEmpty) return null;
    if (_instance != null) return _instance;
    _initializing ??= Supabase.initialize(
      url: projectUrl,
      publishableKey: _publishableKey,
    );
    try {
      await _initializing;
      return _instance ??= SupabaseSessionService._();
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  static SupabaseSessionService get instance {
    if (_instance == null) {
      throw StateError('Supabase is not configured for this build.');
    }
    return _instance!;
  }

  static bool get isConfigured => _publishableKey.trim().isNotEmpty;

  SupabaseClient get client => Supabase.instance.client;

  String? get userId => client.auth.currentUser?.id;

  @override
  Future<String> requireAnonymousUserId() async {
    final session = await ensureAnonymousSession();
    final user = client.auth.currentUser;
    if (user == null || !user.isAnonymous || user.id != session.user.id) {
      throw const SyncFailure('anonymous_session_unavailable');
    }
    return user.id;
  }

  bool get hasAnonymousSession =>
      client.auth.currentUser?.isAnonymous == true &&
      client.auth.currentSession != null;

  /// Returns the persisted anonymous session or creates one when needed.
  /// Concurrent callers share the same sign-in attempt.
  Future<Session> ensureAnonymousSession() async {
    final current = client.auth.currentSession;
    final user = client.auth.currentUser;
    if (current != null && user?.isAnonymous == true) return current;

    final pending = _creatingAnonymousSession;
    if (pending != null) {
      await pending;
      final session = client.auth.currentSession;
      if (session == null || client.auth.currentUser?.isAnonymous != true) {
        throw const AuthException('No se pudo crear la sesion anonima.');
      }
      return session;
    }

    final attempt = client.auth.signInAnonymously().then((_) {});
    _creatingAnonymousSession = attempt;
    try {
      await attempt;
      final session = client.auth.currentSession;
      if (session == null || client.auth.currentUser?.isAnonymous != true) {
        throw const AuthException('No se pudo crear la sesion anonima.');
      }
      return session;
    } finally {
      _creatingAnonymousSession = null;
    }
  }
}

/// Client-side gateway. Row-level security limits identity lookup to the
/// current auth user; event writes include only report-approved columns.
class SupabaseSyncRemoteGateway implements SyncRemoteGateway {
  SupabaseSyncRemoteGateway(this._client);

  final SupabaseClient _client;

  @override
  Future<RemoteStudentIdentity?> resolveOwnStudent(String authUserId) async {
    final result = await _client
        .from('students')
        .select('id,auth_user_id')
        .eq('auth_user_id', authUserId)
        .maybeSingle();
    if (result == null) return null;
    final returnedAuthId = result['auth_user_id'] as String?;
    final studentId = result['id'] as String?;
    if (returnedAuthId != authUserId || studentId == null) {
      throw const SyncFailure('remote_student_identity_mismatch');
    }
    return RemoteStudentIdentity(
      studentId: studentId,
      authUserId: returnedAuthId!,
    );
  }

  @override
  Future<void> insertEmotionEventIfAbsent(Map<String, Object?> event) async {
    try {
      // PostgREST maps this to resolution=ignore-duplicates / ON CONFLICT DO
      // NOTHING, not DO UPDATE. Authenticated only needs the granted INSERT.
      await _client
          .from('emotion_events')
          .upsert(event, onConflict: 'id', ignoreDuplicates: true);
    } on PostgrestException catch (error) {
      if (error.code == '42501') {
        throw const SyncFailure('remote_permission_denied');
      }
      rethrow;
    }
  }

  @override
  Future<void> insertGameEventIfAbsent(Map<String, Object?> event) async {
    try {
      // Keep retries insert-only so they do not require UPDATE privileges.
      await _client
          .from('game_events')
          .upsert(event, onConflict: 'id', ignoreDuplicates: true);
    } on PostgrestException catch (error) {
      if (error.code == '42501') {
        throw const SyncFailure('remote_permission_denied');
      }
      rethrow;
    }
  }
}

/// Calls the server-owned teacher-code redemption flow.
class TeacherCodeRedemptionService {
  TeacherCodeRedemptionService(this._sessions);

  final SupabaseSessionService _sessions;

  Future<void> redeem({
    required String code,
    required String studentName,
    required String schoolStage,
  }) async {
    final session = await _sessions.ensureAnonymousSession();
    final response = await _sessions.client.functions.invoke(
      'redeem-teacher-code',
      body: {
        'code': code,
        'studentName': studentName,
        'schoolStage': schoolStage,
      },
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );

    final data = response.data;
    if (data is Map && data['linked'] == true) {
      SyncScheduler.notifyPending(force: true);
      return;
    }
    throw const TeacherCodeRejectedException();
  }
}

class TeacherCodeRejectedException implements Exception {
  const TeacherCodeRejectedException();

  @override
  String toString() => 'No se pudo validar el codigo docente.';
}
