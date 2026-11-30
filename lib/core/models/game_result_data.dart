/// Report-safe outcome of a game. Rewards and questionnaire answers are
/// intentionally excluded from this model.
sealed class GameResultData {
  const GameResultData();

  Map<String, Object> toJson();

  factory GameResultData.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Game result data must be an object.');
    }

    return switch (json['kind']) {
      'correct_answers' => CorrectAnswersResult(
        correct: _integer(json['correct'], 'correct'),
        total: _integer(json['total'], 'total'),
      ),
      'outcome' => OutcomeGameResult.fromValue(json['value']),
      _ => throw const FormatException('Unknown game result kind.'),
    };
  }

  static int _integer(Object? value, String field) {
    if (value is int) return value;
    throw FormatException('Game result $field must be an integer.');
  }
}

/// Number of correct answers in a fixed set of questions or exercises.
final class CorrectAnswersResult extends GameResultData {
  const CorrectAnswersResult({required this.correct, required this.total})
    : assert(correct >= 0),
      assert(total > 0),
      assert(correct <= total);

  final int correct;
  final int total;

  @override
  Map<String, Object> toJson() => {
    'kind': 'correct_answers',
    'correct': correct,
    'total': total,
  };
}

enum GameOutcome { win, loss, draw }

/// Categorical game outcome where a numeric score would be misleading.
final class OutcomeGameResult extends GameResultData {
  const OutcomeGameResult(this.value);

  final GameOutcome value;

  factory OutcomeGameResult.fromValue(Object? value) {
    for (final outcome in GameOutcome.values) {
      if (outcome.name == value) return OutcomeGameResult(outcome);
    }
    throw const FormatException('Unknown game outcome.');
  }

  @override
  Map<String, Object> toJson() => {'kind': 'outcome', 'value': value.name};
}
