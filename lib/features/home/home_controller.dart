import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/models/accessory.dart';
import '../../core/models/game_result_data.dart';
import '../../core/models/game_state.dart';
import '../../core/models/question_bank_item.dart';
import '../../core/models/proverb_question.dart';
import '../../core/models/student_name.dart';
import '../../core/repositories/player_repository.dart';
import '../../core/repositories/proverb_repository.dart';
import '../../core/repositories/question_bank_repository.dart';
import '../../core/services/storage_service.dart';
import '../collection/pet_name_model.dart';
import 'home_model.dart';

export '../../core/models/accessory.dart' show accessorySlotFor;

class HomeController extends ChangeNotifier {
  HomeController(GameState player, {PlayerRepository? repository})
    : model = HomeModel(player),
      _storage = repository ?? StorageService();
  final HomeModel model;
  final PlayerRepository _storage;
  Future<void> _writeQueue = Future<void>.value();
  Future<void>? _pendingPlayerSave;
  int _playerRevision = 0;
  String? persistenceError;
  GameState get game => model.player;
  String get tab => model.tab;
  String? get activity => model.activity;
  String? get overlay => model.overlay;
  int get challengeEmotion => model.challengeEmotion;
  bool preference(String name) => model.preferences[name] ?? false;
  double get volume => model.volume;

  Future<void> restoreSettings() async {
    if (_storage is! SettingsRepository) return;
    final saved = await (_storage as SettingsRepository).loadSettings();
    if (saved.isEmpty) return;
    model.preferences.addAll(saved);
    model.largeText = saved['Texto grande'] ?? model.largeText;
    model.reduceMotion = saved['Reducir movimiento'] ?? model.reduceMotion;
    model.sound = saved['Sonido'] ?? model.sound;
    model.music = saved['Música'] ?? model.music;
    notifyListeners();
  }

  void setVolume(double value) {
    model.volume = value.clamp(0, 1);
    notifyListeners();
  }

  void setPreference(String name, bool value) {
    model.preferences[name] = value;
    if (name == 'Texto grande') model.largeText = value;
    if (name == 'Reducir movimiento') model.reduceMotion = value;
    notifyListeners();
    if (_storage is SettingsRepository) {
      unawaited(
        _queueWrite(
          () => (_storage as SettingsRepository).saveSetting(name, value),
        ),
      );
    } else {
      unawaited(_persist());
    }
  }

  void chooseChallengeEmotion(int index) {
    model.challengeEmotion = index;
    openActivity('challenge');
  }

  void selectTab(String value) {
    model.tab = value;
    model.activity = null;
    model.previousActivity = null;
    model.overlay = null;
    notifyListeners();
  }

  void openActivity(String id) {
    if (model.activity != null) model.previousActivity = model.activity;
    model.activity = id;
    model.overlay = null;
    notifyListeners();
  }

  void openOverlay(String id) {
    model.overlay = id;
    notifyListeners();
  }

  void back() {
    if (model.activity != null) {
      model.activity = model.previousActivity;
      model.previousActivity = null;
    } else if (model.overlay != null) {
      model.overlay = null;
    } else {
      model.tab = 'Inicio';
    }
    notifyListeners();
  }

  void finishActivity(
    String id, {
    int reward = 3,
    int? xp,
    int? emotion,
    bool repeatable = true,
    GameResultData? resultData,
    bool persistResult = true,
  }) {
    final previousStars = game.starBalance;
    final previousExperience = game.experience;
    game.addReward(reward, id, xp: xp, repeatable: repeatable);
    if (emotion != null) game.unlockedEmotions.add(emotion);
    notifyListeners();
    if (_storage is ActivityRepository && persistResult) {
      unawaited(
        _queueWrite(
          () => (_storage as ActivityRepository).persistActivity(
            game,
            id,
            starsEarned: game.starBalance - previousStars,
            experienceEarned: game.experience - previousExperience,
            resultData: resultData,
          ),
          clearsPersistenceError: true,
        ),
      );
    } else {
      unawaited(_persist());
    }
  }

  /// Records a completed game without changing rewards or player progress.
  void recordActivityResult(String id, GameResultData resultData) {
    if (_storage is! ActivityRepository) return;
    unawaited(
      _queueWrite(
        () => (_storage as ActivityRepository).persistActivity(
          game,
          id,
          starsEarned: 0,
          experienceEarned: 0,
          resultData: resultData,
        ),
      ),
    );
  }

  void markRouletteToday(String date) {
    game.rouletteDate = date;
    notifyListeners();
    unawaited(_persist());
  }

  void setEmotion(int index) {
    game.currentEmotion = index;
    game.mascotMood = switch (index) {
      0 => 'happy',
      1 => 'sad',
      2 => 'angry',
      3 || 5 => 'worried',
      _ => 'neutral',
    };
    game.wellbeing = (game.wellbeing + 3).clamp(0, 100);
    notifyListeners();
    unawaited(_persist());
  }

  void completeCheckIn(
    int index, {
    List<(String, String)> answers = const [],
    String notes = '',
    List<int> stickers = const [],
  }) {
    game.currentEmotion = index;
    game.mascotMood = switch (index) {
      0 => 'happy',
      1 => 'sad',
      2 => 'angry',
      3 || 5 => 'worried',
      _ => 'neutral',
    };
    game.wellbeing = (game.wellbeing + 5).clamp(0, 100);
    if (_storage is EmotionRecordRepository) {
      unawaited(
        _queueWrite(
          () => (_storage as EmotionRecordRepository).persistEmotionRecord(
            game,
            index,
            answers: answers,
            notes: notes,
            stickers: stickers,
          ),
          clearsPersistenceError: true,
        ),
      );
    } else {
      unawaited(_persist());
    }
    notifyListeners();
  }

  bool buy(String id, int price) {
    if (game.ownedAccessories.contains(id)) return toggle(id);
    if (game.starBalance < price) return false;
    game.starBalance -= price;
    game.ownedAccessories.add(id);
    toggle(id);
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  bool toggle(String id) {
    final slot = slotOf(id);
    if (game.equippedAccessories.contains(id)) {
      game.equippedAccessories.remove(id);
    } else {
      game.equippedAccessories.removeWhere((item) => slotOf(item) == slot);
      game.equippedAccessories.add(id);
    }
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  bool updateProfile({
    required String name,
    int? avatarIdx,
    required String grade,
    String? teacherCode,
  }) {
    if (StudentName.validationError(name) != null) return false;
    game.playerName = name.trim();
    if (avatarIdx != null) game.avatarIdx = avatarIdx;
    game.grade = grade;
    if (teacherCode != null) game.teacherCode = teacherCode;
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  Future<List<QuestionBankItem>> loadGameQuestions(
    String gameId, {
    String? schoolStage,
    String? emotion,
  }) {
    if (_storage is QuestionBankRepository) {
      return (_storage as QuestionBankRepository).loadGameQuestions(
        gameId,
        schoolStage: schoolStage,
        emotion: emotion,
      );
    }
    return Future.value(const []);
  }

  Future<List<ProverbQuestion>> loadProverbs({required String schoolStage}) {
    if (_storage is ProverbRepository) {
      return (_storage as ProverbRepository).loadProverbs(
        schoolStage: schoolStage,
      );
    }
    return Future.value(const []);
  }

  /// Precio en estrellas de cambiar de mascota.
  static const petChangePrice = 100;

  /// Cambia la mascota por otra a cambio de [petChangePrice] estrellas.
  /// El alumno deja de tener la anterior (se borra de `student_pets`) y la
  /// La nueva mascota conserva el nombre elegido por el alumno.
  /// Devuelve false si el nombre no es válido, faltan estrellas o es la misma.
  bool changePet(int petIndex, String name) {
    final customName = name.trim();
    if (PetNameModel.validateName(customName) != null) return false;
    if (petIndex == game.avatarIdx) return false;
    if (game.starBalance < petChangePrice) return false;
    game.starBalance -= petChangePrice;
    game.avatarIdx = petIndex;
    game.mascotName = customName;
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  bool renameMascot(String value) {
    final name = value.trim();
    if (PetNameModel.validateName(name) != null) return false;
    game.mascotName = name;
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  Future<void> _persist() {
    _playerRevision++;
    final pending = _pendingPlayerSave;
    if (pending != null) return pending;

    final save = _queueWrite(() async {
      var savedRevision = -1;
      do {
        savedRevision = _playerRevision;
        await _storage.savePlayer(game);
      } while (savedRevision != _playerRevision);
    }, clearsPersistenceError: true);
    late final Future<void> trackedSave;
    trackedSave = save.whenComplete(() {
      if (identical(_pendingPlayerSave, trackedSave)) {
        _pendingPlayerSave = null;
      }
    });
    _pendingPlayerSave = trackedSave;
    return trackedSave;
  }

  Future<void> retryPersistence() => _persist();

  Future<void> _queueWrite(
    Future<void> Function() write, {
    bool clearsPersistenceError = false,
  }) {
    final next = _writeQueue.then((_) => write());
    _writeQueue = next.then<void>(
      (_) {
        if (clearsPersistenceError) persistenceError = null;
      },
      onError: (Object error) {
        persistenceError = error.toString();
        notifyListeners();
      },
    );
    return _writeQueue;
  }

  String slotOf(String id) => accessorySlotFor(id);
}
