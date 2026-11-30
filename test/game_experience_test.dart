// Audio platform substitutes are test-only; no database is opened.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/emotion.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/models/question_bank_item.dart';
import 'package:tuyu/core/models/proverb_question.dart';
import 'package:tuyu/core/repositories/proverb_repository.dart';
import 'package:tuyu/core/repositories/player_repository.dart';
import 'package:tuyu/core/repositories/question_bank_repository.dart';
import 'package:tuyu/features/games/game_view.dart';
import 'package:tuyu/features/games/train_widgets.dart';
import 'package:tuyu/features/games/game_difficulty.dart';
import 'package:tuyu/features/home/home_controller.dart';
import 'package:tuyu/shared/widgets/emotion_picture.dart';

class _Audio extends AudioplayersPlatformInterface {
  final _events = StreamController<AudioEvent>.broadcast(sync: true);
  @override
  Stream<AudioEvent> getEventStream(String playerId) => _events.stream;
  @override
  Future<void> setSourceUrl(
    String playerId,
    String url, {
    bool? isLocal,
    String? mimeType,
  }) async {
    _events.add(
      const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true),
    );
  }

  @override
  Future<int?> getDuration(String playerId) async => null;
  @override
  Future<int?> getCurrentPosition(String playerId) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _GlobalAudio extends GlobalAudioplayersPlatformInterface {
  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _AudioCache extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => '/fake-audio.mp3';
}

class _Repository
    implements PlayerRepository, QuestionBankRepository, ProverbRepository {
  @override
  Future<List<ProverbQuestion>> loadProverbs({
    required String schoolStage,
  }) async => [
    for (var i = 0; i < 10; i++)
      ProverbQuestion(
        id: '$i',
        phraseStart: 'Refran $i',
        optionA: 'Uno',
        optionB: 'Dos',
        optionC: 'Tres',
        optionD: 'Correcta',
        correctOption: 'D',
        schoolStage: schoolStage,
        explanation: 'Explanation',
      ),
  ];
  @override
  Future<void> savePlayer(GameState game) async {}
  @override
  Future<GameState?> loadPlayer() async => null;
  @override
  Future<void> clearPlayer() async {}
  @override
  Future<List<QuestionBankItem>> loadGameQuestions(
    String gameId, {
    String? schoolStage,
    String? emotion,
  }) async => [
    for (var i = 0; i < 10; i++)
      QuestionBankItem(
        id: '$i',
        gameId: gameId,
        emotion: emotions[0].name,
        schoolStage: 'all',
        prompt: 'Question $i',
        correctAnswer: emotions[0].name,
        incorrectAnswers: emotions.skip(1).take(3).map((e) => e.name).toList(),
        displayOrder: i,
        enabled: true,
      ),
  ];
}

Future<HomeController> _open(
  WidgetTester tester,
  String game,
  String grade,
  {int stars = 12, int starBalance = 12, int experience = 0,}
) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final controller = HomeController(
    GameState(
      playerName: 'Alex',
      avatarIdx: 0,
      mascotName: 'Bruno',
      grade: grade,
      stars: stars,
      starBalance: starBalance,
      experience: experience,
    ),
    repository: _Repository(),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: GameView(id: game, controller: controller),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pump();
}

void main() {
  setUp(() {
    AudioCache.instance = _AudioCache();
    AudioplayersPlatformInterface.instance = _Audio();
    GlobalAudioplayersPlatformInterface.instance = _GlobalAudio();
  });

  testWidgets('game header displays the available star balance', (tester) async {
    final controller = await _open(
      tester, 'mirror', 'lower', stars: 90, starBalance: 7,
    );
    expect(find.text('⭐ 7'), findsOneWidget);
    expect(find.text('⭐ 90'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  for (final grade in ['lower', 'upper']) {
    testWidgets('proverbs retain the correct choice and adapt length: $grade', (
      tester,
    ) async {
      final controller = await _open(tester, 'proverbs', grade);
      expect(
        find.text('Pregunta 1 de ${grade == 'lower' ? 5 : 10}'),
        findsOneWidget,
      );
      expect(find.text('D. Correcta'), findsOneWidget);
      for (final label in ['A.', 'B.', 'C.', 'D.']) {
        expect(find.textContaining(label), findsOneWidget);
      }
      expect(find.text('C. Tres'), findsOneWidget);
      await _tap(tester, 'D. Correcta');
      expect(find.text('Explanation'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    });
    testWidgets('quiz adapts choices and waits for the pupil: $grade', (
      tester,
    ) async {
      final controller = await _open(tester, 'mirror', grade);
      expect(
        find.text('Reto 1 de ${grade == 'lower' ? 5 : 8}'),
        findsOneWidget,
      );
      expect(
        find.byType(EmotionPicture),
        findsNWidgets(grade == 'lower' ? 3 : 4),
      );
      await _tap(tester, emotions[0].name);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('Reto 1 de'), findsOneWidget);
      await _tap(tester, 'Siguiente pregunta');
      expect(find.textContaining('Reto 2 de'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    });

    testWidgets('train grows by course and keeps emotion colors: $grade', (
      tester,
    ) async {
      final controller = await _open(tester, 'train', grade);
      final difficulty = GameDifficulty(grade);
      await _tap(tester, 'Comenzar');
      await tester.pump(const Duration(milliseconds: 1200));
      for (var round = 1; round <= 3; round++) {
        var wagons = tester
            .widgetList<TrainWagon>(find.byType(TrainWagon))
            .toList();
        expect(wagons.length, difficulty.trainWagons(round));
        expect(wagons.map((w) => w.emotion).toSet().length, wagons.length);
        for (final wagon in wagons) {
          expect(wagon.color, wagon.emotion!.color);
        }
        final colors = wagons.map((w) => w.color).toList();
        await tester.pump(Duration(seconds: difficulty.trainSeconds(round)));
        wagons = tester
            .widgetList<TrainWagon>(find.byType(TrainWagon))
            .toList();
        expect(wagons.every((w) => w.emotion == null), isTrue);
        expect(wagons.map((w) => w.color), colors);
        await tester.tap(find.byType(TrainWagon).first);
        await tester.pump();
        if (round < 3) {
          await _tap(tester, 'Siguiente ronda');
          await tester.pump(const Duration(milliseconds: 1200));
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    });
  }

  testWidgets('roulette shows unlocked image before the daily limit', (
    tester,
  ) async {
    final controller = await _open(tester, 'roulette', 'lower');
    await _tap(tester, 'Girar la ruleta');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    for (var round = 0; round < 3; round++) {
      expect(
        find.text(emotions[0].name),
        findsWidgets,
        reason:
            'Round $round: ${tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).join(' | ')}',
      );
      await _tap(tester, emotions[0].name);
      await _tap(tester, round < 2 ? 'Siguiente pregunta' : 'Ver resultado');
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.game.rouletteDate, isNotNull);
    expect(controller.game.unlockedEmotions, hasLength(1));
    final unlocked = emotions[controller.game.unlockedEmotions.single];
    expect(find.text('¡${unlocked.name} desbloqueada!'), findsOneWidget);
    expect(
      tester.widget<EmotionPicture>(find.byType(EmotionPicture)).emotion,
      unlocked,
    );
    expect(find.text('La ruleta está descansando'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
