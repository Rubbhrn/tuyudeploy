import '../../core/models/game_state.dart';

class HomeModel {
  HomeModel(this.player);
  final GameState player;
  String tab = 'Inicio';
  String? activity;
  String? previousActivity;
  String? overlay;
  bool sound = true;
  bool music = true;
  bool largeText = false;
  bool reduceMotion = false;
  int challengeEmotion = 0;
  double volume = 0.7;
  final preferences = <String, bool>{
    'Sonido': true,
    'Música': true,
    'Texto grande': false,
    'Reducir movimiento': false,
    'Alto contraste': false,
  };
}
