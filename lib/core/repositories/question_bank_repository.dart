import '../models/question_bank_item.dart';

abstract interface class QuestionBankRepository {
  Future<List<QuestionBankItem>> loadGameQuestions(
    String gameId, {
    String? schoolStage,
    String? emotion,
  });
}
