import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/emotion.dart';
import 'package:tuyu/features/home/home_view.dart';

void main() {
  test('the profile sentence is grammatical for all nine emotions', () {
    expect(emotions.map(emotionCheckInSentence), [
      'Hoy sientes alegría.',
      'Hoy sientes tristeza.',
      'Hoy sientes furia.',
      'Hoy sientes miedo.',
      'Hoy sientes asco.',
      'Hoy sientes ansiedad.',
      'Hoy sientes envidia.',
      'Hoy sientes vergüenza.',
      'Hoy sientes aburrimiento.',
    ]);
  });
}
