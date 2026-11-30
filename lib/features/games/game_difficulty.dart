/// Presentation and session settings only; the question catalog is unchanged.
class GameDifficulty {
  const GameDifficulty(this.schoolStage);

  final String schoolStage;
  bool get guided => schoolStage == 'lower';
  int get quizQuestions => guided ? 5 : 8;
  int get challengeQuestions => guided ? 5 : 8;
  int get proverbQuestions => guided ? 5 : 10;
  int get answerChoices => guided ? 3 : 4;
  int get movementExercises => guided ? 3 : 6;

  int trainWagons(int round) =>
      (guided ? const [3, 4, 6] : const [6, 8, 9])[(round - 1).clamp(0, 2)];
  int trainSeconds(int round) =>
      (guided ? const [10, 8, 6] : const [7, 6, 5])[(round - 1).clamp(0, 2)];
}
