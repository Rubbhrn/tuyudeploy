import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/services/teacher_sos_message_service.dart';

const requestId = '8b2d8201-b0f8-4f6a-a1e9-ef1a8a6a0c37';

class FakeTeacherSosGateway implements TeacherSosMessageGateway {
  TeacherSosAuthResult auth = const TeacherSosAuthResult(
    TeacherSosAuthState.authenticated,
    accessToken: 'test-access-token',
  );
  TeacherSosHttpResponse response = const TeacherSosHttpResponse(200, {
    'accepted': true,
  });
  Future<TeacherSosHttpResponse> Function()? invokeOverride;
  int authCalls = 0;
  int invokeCalls = 0;
  String? lastMessage;
  String? lastRequestId;
  String? lastAccessToken;

  @override
  Future<TeacherSosAuthResult> authenticateAnonymousStudent() async {
    authCalls++;
    return auth;
  }

  @override
  Future<TeacherSosHttpResponse> invoke({
    required String message,
    required String requestId,
    required String accessToken,
  }) async {
    invokeCalls++;
    lastMessage = message;
    lastRequestId = requestId;
    lastAccessToken = accessToken;
    return invokeOverride == null ? response : invokeOverride!();
  }
}

void main() {
  test(
    'sends the text and request id with the anonymous session token',
    () async {
      final gateway = FakeTeacherSosGateway();
      await TeacherSosMessageService(gateway)
          .send('Necesito hablar.', requestId: requestId);

      expect(gateway.lastMessage, 'Necesito hablar.');
      expect(gateway.lastRequestId, requestId);
      expect(gateway.lastAccessToken, 'test-access-token');
      expect(gateway.invokeCalls, 1);
    },
  );

  test(
    'reports an unavailable session without invoking the function',
    () async {
      final gateway = FakeTeacherSosGateway()
        ..auth = const TeacherSosAuthResult(TeacherSosAuthState.unavailable);
      await expectLater(
        TeacherSosMessageService(gateway).send('Ayuda.', requestId: requestId),
        throwsA(
          isA<TeacherSosMessageException>().having(
            (error) => error.failure,
            'failure',
            TeacherSosMessageFailure.sessionUnavailable,
          ),
        ),
      );
      expect(gateway.invokeCalls, 0);
    },
  );

  test('rejects a missing authenticated student', () async {
    final gateway = FakeTeacherSosGateway()
      ..auth = const TeacherSosAuthResult(TeacherSosAuthState.unauthenticated);
    await expectLater(
      TeacherSosMessageService(gateway).send('Ayuda.', requestId: requestId),
      throwsA(
        isA<TeacherSosMessageException>().having(
          (error) => error.failure,
          'failure',
          TeacherSosMessageFailure.unauthenticated,
        ),
      ),
    );
    expect(gateway.invokeCalls, 0);
  });

  test('maps HTTP teacher and provider errors', () async {
    final gateway = FakeTeacherSosGateway()
      ..response = const TeacherSosHttpResponse(403, {
        'error': 'linked_teacher_unavailable',
      });
    await expectLater(
      TeacherSosMessageService(gateway).send('Ayuda.', requestId: requestId),
      throwsA(
        isA<TeacherSosMessageException>().having(
          (error) => error.failure,
          'failure',
          TeacherSosMessageFailure.noLinkedTeacher,
        ),
      ),
    );

    gateway.response = const TeacherSosHttpResponse(502, {
      'error': 'email_rejected',
    });
    await expectLater(
      TeacherSosMessageService(gateway).send('Ayuda.', requestId: requestId),
      throwsA(
        isA<TeacherSosMessageException>().having(
          (error) => error.failure,
          'failure',
          TeacherSosMessageFailure.rejected,
        ),
      ),
    );
  });

  test(
    'classifies an ambiguous HTTP result without changing the request id',
    () async {
      final gateway = FakeTeacherSosGateway()
        ..response = const TeacherSosHttpResponse(503, {
          'error': 'delivery_unknown',
        });
      final service = TeacherSosMessageService(gateway);
      await expectLater(
        service.send('Ayuda.', requestId: requestId),
        throwsA(
          isA<TeacherSosMessageException>().having(
            (error) => error.failure,
            'failure',
            TeacherSosMessageFailure.deliveryUnknown,
          ),
        ),
      );

      gateway.response = const TeacherSosHttpResponse(200, {
        'accepted': true,
        'duplicate': true,
      });
      await service.send('Ayuda.', requestId: requestId);
      expect(gateway.lastRequestId, requestId);
      expect(gateway.invokeCalls, 2);
    },
  );

  test('blocks simultaneous sends with the same request id', () async {
    final gateway = FakeTeacherSosGateway();
    final started = Completer<void>();
    final release = Completer<TeacherSosHttpResponse>();
    gateway.invokeOverride = () {
      if (!started.isCompleted) started.complete();
      return release.future;
    };
    final service = TeacherSosMessageService(gateway);
    final first = service.send('Ayuda.', requestId: requestId);
    await started.future;
    await expectLater(
      service.send('Ayuda.', requestId: requestId),
      throwsA(
        isA<TeacherSosMessageException>().having(
          (error) => error.failure,
          'failure',
          TeacherSosMessageFailure.requestInFlight,
        ),
      ),
    );
    release.complete(const TeacherSosHttpResponse(200, {'accepted': true}));
    await first;
    expect(gateway.invokeCalls, 1);
  });

  test(
    'rejects empty and over-limit messages before making a request',
    () async {
      final gateway = FakeTeacherSosGateway();
      final service = TeacherSosMessageService(gateway);
      for (final message in ['  \n ', '🙂' * 301]) {
        await expectLater(
          service.send(message, requestId: requestId),
          throwsA(isA<TeacherSosMessageException>()),
        );
      }
      expect(gateway.authCalls, 0);
      expect(gateway.invokeCalls, 0);
    },
  );

  test(
    'accepts exactly 300 Unicode code points including combining marks',
    () async {
      final gateway = FakeTeacherSosGateway();
      final service = TeacherSosMessageService(gateway);
      await service.send('á' * 300, requestId: requestId);
      await service.send('e\u0301' * 150, requestId: requestId);
      await expectLater(
        service.send('e\u0301' * 151, requestId: requestId),
        throwsA(
          isA<TeacherSosMessageException>().having(
            (error) => error.failure,
            'failure',
            TeacherSosMessageFailure.tooLong,
          ),
        ),
      );
    },
  );
}
