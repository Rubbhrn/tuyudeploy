import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/repositories/player_repository.dart';
import 'package:tuyu/features/registration/registration_view.dart';

void main() {
  testWidgets('a read failure is shown and retry can reach an empty registry', (
    tester,
  ) async {
    final repository = _FakePlayerRepository()..failNextRead = true;
    await tester.pumpWidget(TuYuApp(repository: repository));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No se pudo recuperar tu sesión'),
      findsOneWidget,
    );
    expect(find.text('¿Cómo te llamas?'), findsNothing);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo te llamas?'), findsOneWidget);
  });

  testWidgets('a write failure is reported and does not enter Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakePlayerRepository()..failWrites = true;
    await tester.pumpWidget(TuYuApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Nora');
    await tester.tap(find.text('Castor'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Luna');
    await tester.ensureVisible(find.text('1.º, 2.º y 3.º de Primaria'));
    await tester.tap(find.text('1.º, 2.º y 3.º de Primaria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), '6162');
    await tester.ensureVisible(find.text('Confirmar y entrar'));
    await tester.tap(find.text('Confirmar y entrar'));
    await tester.pumpAndSettle();

    expect(repository.saveCalls, 1);
    expect(
      find.textContaining('No se pudo guardar el alumno.'),
      findsOneWidget,
    );
    expect(find.text('¿Cómo te llamas?'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });
}

class _FakePlayerRepository implements PlayerRepository {
  bool failNextRead = false;
  bool failWrites = false;
  int saveCalls = 0;

  @override
  Future<GameState?> loadPlayer() async {
    if (failNextRead) {
      failNextRead = false;
      throw StateError('simulated read failure');
    }
    return null;
  }

  @override
  Future<void> savePlayer(GameState game) async {
    saveCalls++;
    if (failWrites) throw StateError('simulated write failure');
  }

  @override
  Future<void> clearPlayer() async {}
}
