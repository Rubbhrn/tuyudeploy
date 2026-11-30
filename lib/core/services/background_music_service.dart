import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class BackgroundMusicService {
  BackgroundMusicService._() : _player = _AudioplayersBackgroundMusicPlayer();

  @visibleForTesting
  BackgroundMusicService.forTesting(this._player);

  static final BackgroundMusicService instance = BackgroundMusicService._();

  final BackgroundMusicPlayer _player;
  bool _isStarted = false;
  bool _startInProgress = false;
  bool _isPausedForActivity = false;

  /// Ajuste "Música" del alumno. Si está desactivado no suena nunca.
  bool _enabled = true;
  bool get enabled => _enabled;

  Future<void> initAndPlay() async {
    if (_isStarted || _startInProgress || !_enabled) return;
    _startInProgress = true;
    try {
      // Start playback before awaiting setup calls. On web, doing async work
      // first can consume Chrome's short-lived user activation and the browser
      // then rejects the play request as autoplay.
      final playback = _player.play();
      _isStarted = true;
      unawaited(_player.setLooping().catchError((Object _) {}));
      unawaited(_player.setVolume(0.25).catchError((Object _) {}));
      await playback;
    } catch (_) {
      _isStarted = false;
    } finally {
      _startInProgress = false;
    }
  }

  /// Enciende o apaga la música de fondo (botón "Música" de Ajustes).
  Future<void> setEnabled(bool value) async {
    if (_enabled == value) return;
    _enabled = value;
    try {
      if (!value) {
        if (_isStarted) await _player.pause();
      } else if (!_isStarted) {
        await initAndPlay();
      } else if (!_isPausedForActivity) {
        await _player.resume();
      }
    } catch (_) {
      // Sin audio disponible: el ajuste se recuerda igualmente.
    }
  }

  Future<void> pauseForOtherAudio() async {
    if (!_isStarted || _isPausedForActivity) return;
    _isPausedForActivity = true;
    await _player.pause();
  }

  Future<void> resumeAfterOtherAudio() async {
    if (!_isStarted || !_isPausedForActivity) return;
    _isPausedForActivity = false;
    if (!_enabled) return;
    await _player.resume();
  }

  Future<void> stop() async {
    _isStarted = false;
    _startInProgress = false;
    _isPausedForActivity = false;
    await _player.stop();
  }
}

@visibleForTesting
abstract interface class BackgroundMusicPlayer {
  Future<void> play();
  Future<void> setLooping();
  Future<void> setVolume(double volume);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
}

class _AudioplayersBackgroundMusicPlayer implements BackgroundMusicPlayer {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> play() => _player.play(AssetSource('audio/ambiente.mp3'));

  @override
  Future<void> setLooping() => _player.setReleaseMode(ReleaseMode.loop);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() => _player.stop();
}
