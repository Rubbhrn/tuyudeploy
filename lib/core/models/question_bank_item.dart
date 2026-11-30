class QuestionBankItem {
  const QuestionBankItem({
    required this.id,
    required this.gameId,
    required this.emotion,
    required this.schoolStage,
    required this.prompt,
    required this.correctAnswer,
    required this.incorrectAnswers,
    required this.displayOrder,
    required this.enabled,
    this.explanation,
  });

  factory QuestionBankItem.fromJson(Map<String, dynamic> json) {
    final incorrect = json['incorrectAnswers'];
    if (incorrect is! List || incorrect.any((value) => value is! String)) {
      throw const FormatException('Opciones incorrectas no válidas.');
    }
    return QuestionBankItem(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      emotion: json['emotion'] as String,
      schoolStage: json['schoolStage'] as String,
      prompt: json['prompt'] as String,
      correctAnswer: json['correctAnswer'] as String,
      incorrectAnswers: incorrect.cast<String>(),
      displayOrder: json['displayOrder'] as int,
      enabled: json['enabled'] as bool? ?? true,
      explanation: json['explanation'] as String?,
    );
  }

  final String id;
  final String gameId;
  final String emotion;
  final String schoolStage;
  final String prompt;
  final String correctAnswer;
  final List<String> incorrectAnswers;
  final int displayOrder;
  final bool enabled;
  final String? explanation;
}
