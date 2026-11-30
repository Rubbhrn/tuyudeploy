import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_session_service.dart';

const maxTeacherSosMessageCodePoints = 300;

enum TeacherSosMessageFailure {
  notConfigured,
  sessionUnavailable,
  unauthenticated,
  noLinkedTeacher,
  deliveryUnknown,
  rejected,
  tooLong,
  requestInFlight,
  requestIdConflict,
  unavailable,
}

class TeacherSosMessageException implements Exception {
  const TeacherSosMessageException(this.failure);

  final TeacherSosMessageFailure failure;
}

enum TeacherSosAuthState { authenticated, unavailable, unauthenticated }

class TeacherSosAuthResult {
  const TeacherSosAuthResult(this.state, {this.accessToken});

  final TeacherSosAuthState state;
  final String? accessToken;
}

class TeacherSosHttpResponse {
  const TeacherSosHttpResponse(this.status, this.data);

  final int status;
  final Object? data;
}

abstract interface class TeacherSosMessageGateway {
  Future<TeacherSosAuthResult> authenticateAnonymousStudent();

  Future<TeacherSosHttpResponse> invoke({
    required String message,
    required String requestId,
    required String accessToken,
  });
}

class SupabaseTeacherSosMessageGateway implements TeacherSosMessageGateway {
  const SupabaseTeacherSosMessageGateway(this._sessions);

  final SupabaseSessionService _sessions;

  @override
  Future<TeacherSosAuthResult> authenticateAnonymousStudent() async {
    Session session;
    try {
      session = await _sessions.ensureAnonymousSession();
    } catch (_) {
      return const TeacherSosAuthResult(TeacherSosAuthState.unavailable);
    }
    if (_sessions.client.auth.currentUser?.isAnonymous != true) {
      return const TeacherSosAuthResult(TeacherSosAuthState.unauthenticated);
    }
    return TeacherSosAuthResult(
      TeacherSosAuthState.authenticated,
      accessToken: session.accessToken,
    );
  }

  @override
  Future<TeacherSosHttpResponse> invoke({
    required String message,
    required String requestId,
    required String accessToken,
  }) async {
    try {
      final response = await _sessions.client.functions.invoke(
        'send-sos-message',
        body: {'message': message, 'requestId': requestId},
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      return TeacherSosHttpResponse(200, response.data);
    } on FunctionException catch (error) {
      return TeacherSosHttpResponse(error.status, error.details);
    }
  }
}

class TeacherSosMessageService {
  TeacherSosMessageService(this._gateway);

  static final Set<String> _inFlightRequestIds = {};
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final TeacherSosMessageGateway _gateway;

  Future<void> send(String message, {required String requestId}) async {
    if (message.trim().isEmpty || !_uuidPattern.hasMatch(requestId)) {
      throw const TeacherSosMessageException(TeacherSosMessageFailure.rejected);
    }
    if (message.runes.length > maxTeacherSosMessageCodePoints) {
      throw const TeacherSosMessageException(TeacherSosMessageFailure.tooLong);
    }
    if (!_inFlightRequestIds.add(requestId)) {
      throw const TeacherSosMessageException(
        TeacherSosMessageFailure.requestInFlight,
      );
    }

    try {
      final auth = await _gateway.authenticateAnonymousStudent();
      if (auth.state == TeacherSosAuthState.unavailable) {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.sessionUnavailable,
        );
      }
      if (auth.state != TeacherSosAuthState.authenticated ||
          auth.accessToken == null ||
          auth.accessToken!.isEmpty) {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.unauthenticated,
        );
      }

      final response = await _gateway.invoke(
        message: message,
        requestId: requestId,
        accessToken: auth.accessToken!,
      );
      final data = response.data;
      if (response.status >= 200 &&
          response.status < 300 &&
          data is Map &&
          data['accepted'] == true) {
        return;
      }
      final code = data is Map ? data['error'] : null;
      if (response.status == 401) {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.unauthenticated,
        );
      }
      if (response.status == 403 || code == 'linked_teacher_unavailable') {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.noLinkedTeacher,
        );
      }
      if (response.status == 409 || code == 'request_id_conflict') {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.requestIdConflict,
        );
      }
      if (code == 'message_too_long') {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.tooLong,
        );
      }
      if (code == 'email_rejected') {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.rejected,
        );
      }
      if (code == 'email_not_configured' || code == 'service_unavailable') {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.unavailable,
        );
      }
      if (code == 'invalid_message') {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.rejected,
        );
      }
      if (code == 'delivery_unknown' || response.status >= 500) {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.deliveryUnknown,
        );
      }
      if (response.status >= 200 && response.status < 300) {
        throw const TeacherSosMessageException(
          TeacherSosMessageFailure.deliveryUnknown,
        );
      }
      throw const TeacherSosMessageException(
        TeacherSosMessageFailure.unavailable,
      );
    } on TeacherSosMessageException {
      rethrow;
    } catch (_) {
      // A transport error cannot prove whether the server already claimed or
      // delivered this request. Reusing requestId is safe and cannot resend.
      throw const TeacherSosMessageException(
        TeacherSosMessageFailure.deliveryUnknown,
      );
    } finally {
      _inFlightRequestIds.remove(requestId);
    }
  }
}
