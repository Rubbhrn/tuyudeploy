import '../models/proverb_question.dart';

abstract interface class ProverbRepository {
  Future<List<ProverbQuestion>> loadProverbs({required String schoolStage});
}
