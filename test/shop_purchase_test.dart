import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/models/pet.dart';
import 'package:tuyu/core/models/school_stage.dart';
import 'package:tuyu/core/models/user.dart';
import 'package:tuyu/features/home/home_view.dart';

void main() {
  testWidgets('cancel leaves stars untouched and confirmation purchases once', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeView(
          user: const User(
            name: 'Alex',
            pet: Pet(name: 'Castor', emoji: '🦫', description: 'Valiente'),
            schoolStage: SchoolStage('1.º, 2.º y 3.º de Primaria'),
            teacherEmail: '',
          ),
          initialGameState: GameState(
            playerName: 'Alex',
            avatarIdx: 0,
            mascotName: 'Bruno',
            grade: 'lower',
            teacherCode: '',
            starBalance: 40,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Colección'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Reloj'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Reloj').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reloj').first);
    await tester.pumpAndSettle();
    expect(find.text('Confirmar compra'), findsOneWidget);
    expect(find.text('Cuesta ⭐ 10 estrellas'), findsOneWidget);
    expect(find.text('Tienes ⭐ 40 estrellas'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('⭐ 40'), findsOneWidget);
    expect(find.text('Toca para poner'), findsNothing);

    await tester.tap(find.text('Reloj').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar compra'));
    await tester.pumpAndSettle();
    expect(find.text('Puesto'), findsOneWidget);
  });
}
