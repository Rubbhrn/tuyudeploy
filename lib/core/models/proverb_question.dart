class ProverbQuestion {
  const ProverbQuestion({
    required this.id,
    required this.phraseStart,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    required this.schoolStage,
    required this.explanation,
  });

  factory ProverbQuestion.fromJson(Map<String, dynamic> json) {
    String requiredText(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('El campo $key del refrán no es válido.');
      }
      return value.trim();
    }

    final id = requiredText('id');
    final phraseStart = requiredText('phrase_start');
    final optionA = requiredText('option_a');
    final optionB = requiredText('option_b');
    final optionC = requiredText('option_c');
    final optionD = requiredText('option_d');
    final correctOption = requiredText('correct_option');
    final schoolStage = requiredText('school_stage');
    final explanation = requiredText('explanation');
    final options = [optionA, optionB, optionC, optionD];

    if (options.toSet().length != 4) {
      throw FormatException('Las opciones del refrán $id deben ser distintas.');
    }
    if (!const {'A', 'B', 'C', 'D'}.contains(correctOption)) {
      throw FormatException('La respuesta correcta de $id no es válida.');
    }
    if (schoolStage != 'lower' && schoolStage != 'upper') {
      throw FormatException('La etapa escolar del refrán $id no es válida.');
    }

    return ProverbQuestion(
      id: id,
      phraseStart: phraseStart,
      optionA: optionA,
      optionB: optionB,
      optionC: optionC,
      optionD: optionD,
      correctOption: correctOption,
      schoolStage: schoolStage,
      explanation: explanation,
    );
  }

  final String id;
  final String phraseStart;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;
  final String schoolStage;
  final String explanation;

  List<(String, String)> get choices => [
    ('A', optionA),
    ('B', optionB),
    ('C', optionC),
    ('D', optionD),
  ];

  String get correctAnswer => switch (correctOption) {
    'A' => optionA,
    'B' => optionB,
    'C' => optionC,
    'D' => optionD,
    _ => throw StateError('Respuesta correcta inválida para $id.'),
  };
}
