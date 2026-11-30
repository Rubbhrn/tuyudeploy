import '../models/game_state.dart';
import '../models/game_result_data.dart';

/// Contrato de persistencia del perfil y progreso del alumno.
/// Las vistas trabajan con el perfil sin depender de SQL ni del motor local.
abstract interface class PlayerRepository {
  Future<void> savePlayer(GameState game);
  Future<GameState?> loadPlayer();
  Future<void> clearPlayer();
}

abstract interface class ActivityRepository {
  Future<void> persistActivity(
    GameState game,
    String activityId, {
    required int starsEarned,
    required int experienceEarned,
    GameResultData? resultData,
  });
}

abstract interface class EmotionRecordRepository {
  Future<void> persistEmotionRecord(
    GameState game,
    int emotionIndex, {
    required List<(String, String)> answers,
    required String notes,
    required List<int> stickers,
  });
}

abstract interface class SettingsRepository {
  Future<Map<String, bool>> loadSettings();
  Future<void> saveSetting(String name, bool value);
}
