import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/services/teacher_sos_message_service.dart';
import 'package:tuyu/features/games/game_view.dart';
import 'package:tuyu/features/home/home_controller.dart';

class _FakeSosGateway implements TeacherSosMessageGateway {
  _FakeSosGateway(this.responses);

  final List<TeacherSosHttpResponse> responses;
  final requestIds = <String>[];
  final messages = <String>[];

  @override
  Future<TeacherSosAuthResult> authenticateAnonymousStudent() async =>
      const TeacherSosAuthResult(
        TeacherSosAuthState.authenticated,
        accessToken: 'fake-token',
      );

  @override
  Future<TeacherSosHttpResponse> invoke({
    required String message,
    required String requestId,
    required String accessToken,
  }) async {
    requestIds.add(requestId);
    messages.add(message);
    return responses.removeAt(0);
  }
}

HomeController _controller() => HomeController(
  GameState(
    playerName: 'Alumno de prueba',
    avatarIdx: 0,
    mascotName: 'Capibara',
    grade: 'upper',
  ),
);

Widget _app(HomeController controller, TeacherSosMessageGateway gateway) =>
    MaterialApp(
      home: Scaffold(
        body: GameView(
          id: 'sos-teacher',
          controller: controller,
          teacherSosGateway: gateway,
        ),
      ),
    );

Future<void> _confirmSend(WidgetTester tester, String buttonLabel) async {
  await tester.ensureVisible(find.text(buttonLabel));
  await tester.tap(find.text(buttonLabel));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Enviar').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SOS form sends its text and confirms accepted delivery', (
    tester,
  ) async {
    final controller = _controller();
    final gateway = _FakeSosGateway([
      const TeacherSosHttpResponse(200, {'accepted': true}),
    ]);
    await tester.pumpWidget(_app(controller, gateway));
    final input = tester.widget<TextField>(find.byType(TextField));
    input.controller!.text = 'Necesito ayuda 🙂';
    input.onChanged?.call(input.controller!.text);
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(
      field.decoration?.counterText,
      '${'Necesito ayuda 🙂'.runes.length}/300',
    );
    await _confirmSend(tester, 'Revisar y enviar');

    expect(gateway.messages, ['Necesito ayuda 🙂']);
    expect(gateway.requestIds, hasLength(1));
    expect(
      gateway.requestIds.single,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          caseSensitive: false,
        ),
      ),
    );
    expect(
      find.textContaining('tu mensaje para el profesor vinculado'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('ambiguous SOS retry reuses the original id and text', (
    tester,
  ) async {
    final controller = _controller();
    final gateway = _FakeSosGateway([
      const TeacherSosHttpResponse(503, {'error': 'delivery_unknown'}),
      const TeacherSosHttpResponse(200, {'accepted': true, 'duplicate': true}),
    ]);
    await tester.pumpWidget(_app(controller, gateway));
    final input = tester.widget<TextField>(find.byType(TextField));
    input.controller!.text = 'Necesito ayuda.';
    input.onChanged?.call(input.controller!.text);
    await tester.pump();
    await _confirmSend(tester, 'Revisar y enviar');

    expect(find.text('Reintentar de forma segura'), findsOneWidget);
    await _confirmSend(tester, 'Reintentar de forma segura');
    expect(gateway.messages, ['Necesito ayuda.', 'Necesito ayuda.']);
    expect(gateway.requestIds, hasLength(2));
    expect(gateway.requestIds[0], gateway.requestIds[1]);
    expect(
      find.textContaining('tu mensaje para el profesor vinculado'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
