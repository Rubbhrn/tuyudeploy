import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/models/pet.dart';
import 'package:tuyu/core/models/school_stage.dart';
import 'package:tuyu/core/models/user.dart';
import 'package:tuyu/features/home/home_view.dart';

void main() {
  testWidgets('profile shows current star balance and tracks a shop purchase', (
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
            stars: 100,
            starBalance: 35,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('⭐ 35 estrellas'), findsOneWidget);
    expect(find.text('⭐ 100 estrellas'), findsNothing);
    expect(find.text('35'), findsOneWidget);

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
    await tester.tap(find.text('Confirmar compra'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('⭐ 25 estrellas'), findsOneWidget);
    expect(find.text('⭐ 35 estrellas'), findsNothing);
    expect(find.text('25'), findsOneWidget);
  });
}
