import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/game_state.dart';

GameState _state(int experience) => GameState(
  playerName: 'Alex',
  avatarIdx: 0,
  mascotName: 'Bruno',
  grade: 'lower',
  experience: experience,
);

void main() {
  test('keeps historical progress through level 10', () {
    expect(_state(0).mascotLevel, 1);
    expect(_state(49).mascotLevel, 1);
    expect(_state(50).mascotLevel, 2);
    expect(_state(450).mascotLevel, 10);
    expect(_state(499).mascotLevel, 10);
  });

  test('level costs increase gradually through middle and late levels', () {
    expect(GameState.experienceForNextLevel(1), 50);
    expect(GameState.experienceForNextLevel(10), 55);
    expect(GameState.experienceForNextLevel(50), 255);
    expect(GameState.experienceForNextLevel(99), 500);
    expect(_state(GameState.experienceAtLevel(50)).mascotLevel, 50);
    expect(_state(GameState.experienceAtLevel(50) - 1).mascotLevel, 49);
  });

  test('level 100 is capped and further rewards cannot create level 101', () {
    final max = GameState.experienceAtLevel(GameState.maxMascotLevel);
    expect(_state(max - 1).mascotLevel, 99);
    expect(_state(max).mascotLevel, 100);
    expect(_state(max + 100000).mascotLevel, 100);
    expect(_state(max).experienceToNextMascotLevel, 0);
  });

  test('serialized legacy experience remains unchanged', () {
    final oldSave = GameState.fromJson({
      'playerName': 'Alex',
      'avatarIdx': 0,
      'mascotName': 'Bruno',
      'grade': 'lower',
      'experience': 287,
    });
    expect(oldSave.experience, 287);
    expect(oldSave.mascotLevel, 6);
    expect(oldSave.mascotLevelProgress, 37);
  });
}
