import 'dart:math';

import '../../core/models/proverb_question.dart';

List<(String, String)> proverbChoicesInDisplayOrder(ProverbQuestion question) =>
    question.choices;

List<ProverbQuestion> selectRandomProverbs(
  Iterable<ProverbQuestion> questions, {
  int count = 10,
  Random? random,
}) {
  final shuffled = questions.toList()..shuffle(random ?? Random());
  return shuffled.take(max(0, count)).toList();
}
