import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Hace sonar un "pop" cada vez que se pulsa algo que se puede tocar
/// (botones, tarjetas, interruptores...). Se apaga con el ajuste "Sonido".
class TapSoundService {
  TapSoundService._();
  static final TapSoundService instance = TapSoundService._();

  static const _asset = 'audio/pop.mp3';

  /// Máximo desplazamiento del dedo para que cuente como pulsación y no
  /// como arrastre o scroll.
  static const _maxMove = 18.0;

  AudioPlayer? _player;
  bool _enabled = true;
  bool get enabled => _enabled;

  final Map<int, (Offset, bool)> _downs = {};

  void setEnabled(bool value) {
    _enabled = value;
    if (!value) unawaited(_player?.stop().catchError((Object _) {}));
  }

  /// Envuelve la app: escucha todas las pulsaciones sin interferir con ellas.
  Widget wrap(Widget child) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _onDown,
    onPointerUp: _onUp,
    onPointerCancel: (event) => _downs.remove(event.pointer),
    child: child,
  );

  void _onDown(PointerDownEvent event) {
    if (!_enabled) return;
    // Se mira qué hay debajo del dedo ANTES de que el toque cambie la
    // pantalla.
    _downs[event.pointer] = (event.position, _isTappable(event));
  }

  void _onUp(PointerUpEvent event) {
    final down = _downs.remove(event.pointer);
    if (!_enabled || down == null) return;
    final (start, tappable) = down;
    if (!tappable || (event.position - start).distance > _maxMove) return;
    unawaited(_play());
  }

  /// true si bajo el dedo hay algo con acción de pulsar.
  bool _isTappable(PointerDownEvent event) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      event.position,
      event.viewId,
    );
    return result.path.any((entry) => isTappableTarget(entry.target));
  }

  /// GestureDetector guarda su acción en [RenderSemanticsGestureHandler];
  /// los botones de Material (InkWell) la guardan en un widget Semantics.
  @visibleForTesting
  static bool isTappableTarget(HitTestTarget target) => switch (target) {
    RenderSemanticsGestureHandler(:final onTap, :final onLongPress) =>
      onTap != null || onLongPress != null,
    SemanticsAnnotationsMixin(:final properties) =>
      properties.onTap != null || properties.onLongPress != null,
    _ => false,
  };

  Future<void> _play() async {
    try {
      final player = _player ??= await _createPlayer();
      await player.stop();
      await player.play(AssetSource(_asset), volume: .6);
    } catch (_) {
      // Sin audio disponible: la app sigue funcionando en silencio.
    }
  }

  Future<AudioPlayer> _createPlayer() async {
    final player = AudioPlayer();
    try {
      // En Android reduce el retraso entre el toque y el sonido.
      await player.setPlayerMode(PlayerMode.lowLatency);
    } catch (_) {}
    await player.setReleaseMode(ReleaseMode.stop);
    return player;
  }
}
