import 'dart:math';

/// Una pregunta y sus opciones, identificadas por el índice de emoción.
class EmotionQuestion {
  const EmotionQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
  });

  EmotionQuestion shuffled(Random random) => EmotionQuestion(
    prompt: prompt,
    options: [...options]..shuffle(random),
    answer: answer,
  );

  final String prompt;
  final List<int> options;
  final int answer;
}
