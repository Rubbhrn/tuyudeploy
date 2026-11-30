import 'dart:math';

import '../../core/models/emotion.dart';
import '../../core/models/question_bank_item.dart';
import 'emotion_question.dart';

EmotionQuestion emotionQuestionFromBankItem(QuestionBankItem item) {
  final names = [item.correctAnswer, ...item.incorrectAnswers];
  final options = names
      .map((name) => emotions.indexWhere((emotion) => emotion.name == name))
      .toList();
  if (options.any((index) => index < 0) ||
      options.toSet().length != options.length) {
    throw FormatException('Opciones inv\u00e1lidas para ${item.id}.');
  }
  return EmotionQuestion(
    prompt: item.prompt,
    options: options,
    answer: options.first,
  );
}

List<EmotionQuestion> randomQuestionSet(
  Iterable<QuestionBankItem> items, {
  int count = 3,
  Random? random,
}) {
  final rng = random ?? Random();
  final questions = items.map(emotionQuestionFromBankItem).toList()
    ..shuffle(rng);
  return questions
      .take(max(0, count))
      .map((question) => question.shuffled(rng))
      .toList();
}
