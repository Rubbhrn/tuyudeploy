import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../core/services/background_music_service.dart';

/// Fases de la respiración: inspirar, mantener y soltar el aire.
class _BreathPhase {
  const _BreathPhase(this.icon, this.label, this.title);
  final String icon;
  final String label;
  final String title;
}

const _phases = [
  _BreathPhase('⬆️', 'Inspira', 'Inspira por la nariz'),
  _BreathPhase('⏸️', 'Mantén', 'Mantén el aire'),
  _BreathPhase('⬇️', 'Suelta', 'Suelta el aire despacio'),
];

/// Ejercicio de respiración guiada 4-4-4 con un círculo que se infla,
/// se queda quieto y se desinfla.
class BreathingExercise extends StatefulWidget {
  const BreathingExercise({
    super.key,
    required this.onFinished,
    this.phaseSeconds = 4,
    this.cycles = 3,
    this.soundEnabled = true,
  });

  /// Se llama cuando el niño pulsa "Terminar" tras completar las respiraciones.
  final VoidCallback onFinished;
  final int phaseSeconds;

  /// Número de respiraciones completas.
  final int cycles;

  /// Si es true suena una respiración al inspirar y otra al soltar el aire.
  final bool soundEnabled;

  @override
  State<BreathingExercise> createState() => _BreathingExerciseState();
}

class _BreathingExerciseState extends State<BreathingExercise>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFF81D4FA);
  static const _minCircle = 150.0;
  static const _maxCircle = 220.0;

  late final AnimationController _controller;
  bool _running = false;
  bool _done = false;
  int _completedCycles = 0;
  double _lastValue = 0;

  /// Sonidos de respiración (solo se crea si el sonido está activado).
  AudioPlayer? _player;

  /// Fase que ya ha sonado en esta respiración, para no repetirla.
  int _soundedPhase = -1;

  int get _cycleSeconds => widget.phaseSeconds * _phases.length;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: _cycleSeconds),
    )..addListener(_onTick);
  }

  @override
  void dispose() {
    _controller.dispose();
    _stopSound();
    unawaited(_player?.dispose());
    super.dispose();
  }

  /// Inspirar suena al empezar la fase 0, soltar al empezar la fase 2 y
  /// mantener se queda en silencio.
  void _playPhaseSound(int phase) {
    if (!widget.soundEnabled || phase == _soundedPhase) return;
    _soundedPhase = phase;
    final file = switch (phase) {
      0 => 'audio/inspirar.mp3',
      2 => 'audio/expirar.mp3',
      _ => null,
    };
    if (file == null) return;
    final player = _player ??= AudioPlayer();
    unawaited(() async {
      try {
        await player.stop();
        await player.play(AssetSource(file));
      } catch (_) {
        // Sin audio disponible: el ejercicio sigue funcionando en silencio.
      }
    }());
  }

  void _stopSound() {
    if (!widget.soundEnabled) return;
    unawaited(_player?.stop().catchError((Object _) {}));
    unawaited(BackgroundMusicService.instance.resumeAfterOtherAudio());
  }

  void _onTick() {
    // Cuando el valor "da la vuelta" se ha completado una respiración.
    if (_running && _controller.value < _lastValue) {
      _completedCycles++;
      _soundedPhase = -1;
      if (_completedCycles >= widget.cycles) {
        _running = false;
        _controller.stop();
        _controller.value = 0;
        _stopSound();
        setState(() {
          _running = false;
          _done = true;
        });
        _lastValue = 0;
        return;
      }
    }
    _lastValue = _controller.value;
    if (_running) _playPhaseSound(_phaseIndex);
  }

  void _start() {
    setState(() {
      _running = true;
      _done = false;
      _completedCycles = 0;
      _lastValue = 0;
      _soundedPhase = -1;
    });
    if (widget.soundEnabled) {
      // La música de fondo se pausa para que se oiga bien la respiración.
      unawaited(BackgroundMusicService.instance.pauseForOtherAudio());
    }
    _playPhaseSound(0);
    _controller
      ..value = 0
      ..repeat();
  }

  void _stop() {
    _running = false;
    _controller
      ..stop()
      ..value = 0;
    _lastValue = 0;
    _stopSound();
    setState(() {});
  }

  /// Segundos transcurridos dentro de la respiración actual.
  double get _elapsed => _controller.value * _cycleSeconds;

  int get _phaseIndex =>
      (_elapsed ~/ widget.phaseSeconds).clamp(0, _phases.length - 1);

  int get _secondsLeft =>
      widget.phaseSeconds - (_elapsed % widget.phaseSeconds).floor();

  /// 0 = círculo pequeño, 1 = círculo grande.
  double get _inflation {
    if (!_running) return 0;
    final phaseProgress =
        (_elapsed % widget.phaseSeconds) / widget.phaseSeconds;
    return switch (_phaseIndex) {
      0 => Curves.easeInOut.transform(phaseProgress),
      1 => 1,
      _ => 1 - Curves.easeInOut.transform(phaseProgress),
    };
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final phase = _phases[_phaseIndex];
      final circle = _minCircle + (_maxCircle - _minCircle) * _inflation;
      return Column(
        children: [
          const SizedBox(height: 8),
          _buildCircle(circle, phase),
          const SizedBox(height: 22),
          Text(
            _done
                ? '¡Muy bien!'
                : _running
                ? phase.title
                : '¿Estás listo?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            _done
                ? 'Has completado ${widget.cycles} respiraciones. ¿Cómo te sientes?'
                : _running
                ? 'Respiración ${_completedCycles + 1} de ${widget.cycles}'
                : 'Sigue el círculo y respira despacio',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              for (var i = 0; i < _phases.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _PhaseCard(
                    phase: _phases[i],
                    seconds: widget.phaseSeconds,
                    active: _running && _phaseIndex == i,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 26),
          if (_done) ...[
            _BreathButton(
              icon: '🌟',
              text: 'Terminar',
              onTap: widget.onFinished,
            ),
            TextButton(
              onPressed: _start,
              child: const Text('Respirar otra vez'),
            ),
          ] else if (_running)
            _BreathButton(icon: '⏹️', text: 'Parar', onTap: _stop)
          else
            _BreathButton(
              icon: '🫁',
              text: 'Empezar a respirar',
              onTap: _start,
            ),
        ],
      );
    },
  );

  Widget _buildCircle(double circle, _BreathPhase phase) => SizedBox.square(
    dimension: 280,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Anillos exteriores fijos.
        _ring(280, .10),
        _ring(250, .16),
        // Círculo que respira.
        Container(
          width: circle,
          height: circle,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _accent.withValues(alpha: .10 + .15 * _inflation),
                const Color(0xFF2B4C6F).withValues(alpha: .55),
              ],
            ),
            border: Border.all(
              color: _accent.withValues(alpha: .55 + .35 * _inflation),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withValues(alpha: .15 + .25 * _inflation),
                blurRadius: 20 + 25 * _inflation,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: _running
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_secondsLeft',
                        style: const TextStyle(
                          fontSize: 48,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        phase.label,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  )
                : Text(
                    _done ? '😌' : '🌬️',
                    style: const TextStyle(fontSize: 52),
                  ),
          ),
        ),
      ],
    ),
  );

  Widget _ring(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: _accent.withValues(alpha: alpha),
        width: 1.5,
      ),
    ),
  );
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({
    required this.phase,
    required this.seconds,
    required this.active,
  });

  final _BreathPhase phase;
  final int seconds;
  final bool active;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(
      color: active
          ? const Color(0xFF81D4FA).withValues(alpha: .18)
          : Colors.white.withValues(alpha: .05),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: active
            ? const Color(0xFF81D4FA)
            : Colors.white.withValues(alpha: .12),
        width: active ? 2 : 1,
      ),
    ),
    child: Column(
      children: [
        Text(phase.icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 8),
        Text(
          phase.label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          '${seconds}s',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _BreathButton extends StatelessWidget {
  const _BreathButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final String icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 60,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9EDCF7), Color(0xFF4FC3F7)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x554FC3F7), blurRadius: 16),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: const Color(0xFF14254A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    ),
  );
}
