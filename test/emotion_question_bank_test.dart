import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/emotion.dart';
import 'package:tuyu/core/models/question_bank_item.dart';
import 'package:tuyu/features/games/emotion_question_bank.dart';

void main() {
  List<QuestionBankItem> questions(String gameId) => [
    for (var index = 0; index < 30; index++)
      QuestionBankItem(
        id: '$gameId-$index',
        gameId: gameId,
        emotion: emotions[index % emotions.length].name,
        schoolStage: 'all',
        prompt: 'Pregunta local $index',
        correctAnswer: emotions[0].name,
        incorrectAnswers: emotions.skip(1).take(3).map((e) => e.name).toList(),
        displayOrder: index,
        enabled: true,
      ),
  ];

  test(
    'local sessions contain distinct questions and valid shuffled answers',
    () {
      final bank = questions('mirror');
      for (var seed = 0; seed < 30; seed++) {
        final session = randomQuestionSet(bank, count: 5, random: Random(seed));
        expect(session.length, 5);
        expect(session.map((q) => q.prompt).toSet().length, 5);
        for (final question in session) {
          expect(question.options.toSet().length, 4);
          expect(question.options.where((v) => v == question.answer).length, 1);
          expect(question.options.every((v) => v >= 0 && v < 9), isTrue);
        }
      }
    },
  );

  test('shuffling a session does not mutate its source catalog', () {
    final bank = questions('detective');
    final original = bank.map((item) => [...item.incorrectAnswers]).toList();
    for (var seed = 0; seed < 30; seed++) {
      randomQuestionSet(bank, count: 5, random: Random(seed));
    }
    expect(bank.map((item) => item.incorrectAnswers), original);
  });
}
