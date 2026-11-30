import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/models/game_state.dart';
import 'package:tuyu/core/repositories/player_repository.dart';
import 'package:tuyu/features/home/home_controller.dart';

void main() {
  test(
    'confirmed purchases deduct once and persist ownership and balance',
    () async {
      final repository = _FakePlayerRepository();
      final controller = HomeController(
        GameState(
          playerName: 'Alex',
          avatarIdx: 0,
          mascotName: 'Bruno',
          grade: 'lower',
          teacherCode: '',
          starBalance: 40,
        ),
        repository: repository,
      );

      // A cancelled confirmation performs no controller operation.
      expect(controller.game.starBalance, 40);
      expect(controller.game.ownedAccessories, isEmpty);

      expect(controller.buy('cap', 15), isTrue);
      expect(controller.game.starBalance, 25);
      expect(controller.game.ownedAccessories, contains('cap'));
      // A rapid second tap on the now-owned item equips it; it cannot charge again.
      expect(controller.buy('cap', 15), isTrue);
      expect(controller.game.starBalance, 25);
      expect(controller.game.ownedAccessories, contains('cap'));
      await controller.retryPersistence();
      expect(repository.lastSavedBalance, 25);
      expect(repository.lastSavedAccessories, contains('cap'));
      controller.dispose();
    },
  );

  test('insufficient stars do not buy an item or change the balance', () {
    final controller = HomeController(
      GameState(
        playerName: 'Alex',
        avatarIdx: 0,
        mascotName: 'Bruno',
        grade: 'lower',
        teacherCode: '',
        starBalance: 3,
      ),
      repository: _FakePlayerRepository(),
    );
    expect(controller.buy('cap', 15), isFalse);
    expect(controller.game.starBalance, 3);
    expect(controller.game.ownedAccessories, isEmpty);
    controller.dispose();
  });

  test(
    'player writes are serialized, coalesced, and expose failures',
    () async {
      final repository = _FakePlayerRepository();
      final controller = HomeController(
        GameState(
          playerName: 'Alex',
          avatarIdx: 0,
          mascotName: 'Bruno',
          grade: 'lower',
          teacherCode: '',
        ),
        repository: repository,
      );

      controller.updateProfile(
        name: 'First',
        avatarIdx: 1,
        grade: 'lower',
        teacherCode: '',
      );
      controller.updateProfile(
        name: 'Second',
        avatarIdx: 2,
        grade: 'upper',
        teacherCode: '',
      );
      controller.updateProfile(
        name: 'Final',
        avatarIdx: 3,
        grade: 'upper',
        teacherCode: '',
      );
      await controller.retryPersistence();

      expect(repository.maxConcurrentWrites, 1);
      expect(controller.game.playerName, 'Final');
      expect(repository.lastSavedName, 'Final');
      expect(repository.lastSavedAvatar, 3);

      repository.failWrites = true;
      controller.updateProfile(
        name: 'Failed write',
        avatarIdx: 4,
        grade: 'upper',
        teacherCode: '',
      );
      await controller.retryPersistence();
      expect(controller.persistenceError, contains('simulated write failure'));

      repository.failWrites = false;
      await controller.retryPersistence();
      expect(controller.persistenceError, isNull);
      expect(repository.lastSavedName, 'Failed write');
      expect(repository.lastSavedAvatar, 4);
      controller.dispose();
    },
  );

  test('a student name can be updated and is trimmed', () async {
    final repository = _FakePlayerRepository();
    final controller = HomeController(
      GameState(
        playerName: '',
        avatarIdx: 0,
        mascotName: 'Bruno',
        grade: 'lower',
        teacherCode: '',
      ),
      repository: repository,
    );
    controller.updateProfile(name: '  Alex  ', grade: 'lower');
    expect(controller.game.playerName, 'Alex');
    controller.updateProfile(name: 'Another name', grade: 'upper');
    await controller.retryPersistence();
    expect(controller.game.playerName, 'Another name');
    expect(repository.lastSavedName, 'Another name');
    expect(controller.game.grade, 'upper');
    controller.dispose();
  });
}

class _FakePlayerRepository implements PlayerRepository {
  bool failWrites = false;
  int _activeWrites = 0;
  int maxConcurrentWrites = 0;
  String? lastSavedName;
  int? lastSavedAvatar;
  int? lastSavedBalance;
  Set<String> lastSavedAccessories = {};

  @override
  Future<GameState?> loadPlayer() async => null;

  @override
  Future<void> savePlayer(GameState game) async {
    _activeWrites++;
    if (_activeWrites > maxConcurrentWrites) {
      maxConcurrentWrites = _activeWrites;
    }
    try {
      await Future<void>.delayed(Duration.zero);
      if (failWrites) throw StateError('simulated write failure');
      lastSavedName = game.playerName;
      lastSavedAvatar = game.avatarIdx;
      lastSavedBalance = game.starBalance;
      lastSavedAccessories = {...game.ownedAccessories};
    } finally {
      _activeWrites--;
    }
  }

  @override
  Future<void> clearPlayer() async {}
}
