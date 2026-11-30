import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Postura del muñeco en un instante.
///
/// Los ángulos van en radianes y son absolutos en pantalla:
/// 0 = hacia abajo, pi/2 = hacia la derecha, pi = hacia arriba,
/// -pi/2 = hacia la izquierda. "Izquierda" es el lado izquierdo de la pantalla.
class Pose {
  const Pose({
    this.torso = 0,
    this.leftArm = -0.25,
    this.leftForearm = -0.15,
    this.rightArm = 0.25,
    this.rightForearm = 0.15,
    this.leftThigh = -0.1,
    this.leftShin = -0.1,
    this.rightThigh = 0.1,
    this.rightShin = 0.1,
    this.lift = 0,
  });

  /// Inclinación del tronco (positivo = hacia la derecha).
  final double torso;
  final double leftArm, leftForearm, rightArm, rightForearm;
  final double leftThigh, leftShin, rightThigh, rightShin;

  /// Altura del salto (en las mismas unidades que el cuerpo).
  final double lift;

  static Pose lerp(Pose a, Pose b, double t) {
    double l(double x, double y) => lerpDouble(x, y, t)!;
    return Pose(
      torso: l(a.torso, b.torso),
      leftArm: l(a.leftArm, b.leftArm),
      leftForearm: l(a.leftForearm, b.leftForearm),
      rightArm: l(a.rightArm, b.rightArm),
      rightForearm: l(a.rightForearm, b.rightForearm),
      leftThigh: l(a.leftThigh, b.leftThigh),
      leftShin: l(a.leftShin, b.leftShin),
      rightThigh: l(a.rightThigh, b.rightThigh),
      rightShin: l(a.rightShin, b.rightShin),
      lift: l(a.lift, b.lift),
    );
  }
}

class Exercise {
  const Exercise({
    required this.name,
    required this.instruction,
    required this.poses,
    this.stepDuration = const Duration(milliseconds: 600),
  });

  final String name;
  final String instruction;

  /// Posturas clave; la animación pasa de una a otra en bucle.
  final List<Pose> poses;
  final Duration stepDuration;
}

const _stand = Pose();

const List<Exercise> movementExercises = [
  Exercise(
    name: 'Saltos de tijera',
    instruction: 'Salta abriendo piernas y brazos. ¡Haz 10!',
    stepDuration: Duration(milliseconds: 450),
    poses: [
      _stand,
      Pose(
        leftArm: -2.6,
        leftForearm: -2.9,
        rightArm: 2.6,
        rightForearm: 2.9,
        leftThigh: -0.4,
        leftShin: -0.4,
        rightThigh: 0.4,
        rightShin: 0.4,
        lift: 0.7,
      ),
    ],
  ),
  Exercise(
    name: 'Sentadillas',
    instruction: 'Baja como si te sentaras en una silla y vuelve a subir. ¡Haz 8!',
    stepDuration: Duration(milliseconds: 800),
    poses: [
      _stand,
      Pose(
        leftArm: -1.57,
        leftForearm: -1.57,
        rightArm: 1.57,
        rightForearm: 1.57,
        leftThigh: -1.25,
        leftShin: 0.15,
        rightThigh: 1.25,
        rightShin: -0.15,
      ),
    ],
  ),
  Exercise(
    name: 'Toca el cielo',
    instruction: 'Estira los brazos muy arriba y ponte de puntillas. ¡Haz 6!',
    stepDuration: Duration(milliseconds: 900),
    poses: [
      _stand,
      Pose(
        leftArm: -2.95,
        leftForearm: -3.05,
        rightArm: 2.95,
        rightForearm: 3.05,
        leftThigh: -0.05,
        leftShin: -0.05,
        rightThigh: 0.05,
        rightShin: 0.05,
        lift: 0.35,
      ),
    ],
  ),
  Exercise(
    name: 'Rodillas arriba',
    instruction: 'Marcha en el sitio subiendo mucho las rodillas. ¡Haz 12!',
    stepDuration: Duration(milliseconds: 450),
    poses: [
      Pose(
        leftThigh: -1.35,
        leftShin: -0.1,
        rightThigh: 0.05,
        rightShin: 0.05,
        rightArm: 2.3,
        rightForearm: 3.0,
        leftArm: -0.3,
        leftForearm: -0.2,
      ),
      _stand,
      Pose(
        rightThigh: 1.35,
        rightShin: 0.1,
        leftThigh: -0.05,
        leftShin: -0.05,
        leftArm: -2.3,
        leftForearm: -3.0,
        rightArm: 0.3,
        rightForearm: 0.2,
      ),
      _stand,
    ],
  ),
  Exercise(
    name: 'Árbol que se mueve',
    instruction: 'Brazos arriba e inclínate a un lado y al otro. ¡Haz 6!',
    stepDuration: Duration(milliseconds: 1000),
    poses: [
      Pose(
        torso: 0.4,
        leftArm: -3.5,
        leftForearm: -3.7,
        rightArm: 2.4,
        rightForearm: 2.6,
        leftThigh: -0.15,
        leftShin: -0.15,
        rightThigh: 0.15,
        rightShin: 0.15,
      ),
      Pose(
        torso: -0.4,
        leftArm: -2.4,
        leftForearm: -2.6,
        rightArm: 3.5,
        rightForearm: 3.7,
        leftThigh: -0.15,
        leftShin: -0.15,
        rightThigh: 0.15,
        rightShin: 0.15,
      ),
    ],
  ),
];

/// Personaje animado que repite un ejercicio en bucle, como un GIF.
class ExerciseAnimation extends StatefulWidget {
  const ExerciseAnimation({
    super.key,
    required this.exercise,
    this.size = 220,
  });

  final Exercise exercise;
  final double size;

  @override
  State<ExerciseAnimation> createState() => _ExerciseAnimationState();
}

class _ExerciseAnimationState extends State<ExerciseAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration)
      ..repeat();
  }

  Duration get _duration =>
      widget.exercise.stepDuration * widget.exercise.poses.length;

  @override
  void didUpdateWidget(covariant ExerciseAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise != widget.exercise) {
      _controller
        ..duration = _duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Pose _poseAt(double t) {
    final poses = widget.exercise.poses;
    final scaled = t * poses.length;
    final index = scaled.floor() % poses.length;
    final local = Curves.easeInOut.transform(scaled - scaled.floor());
    return Pose.lerp(poses[index], poses[(index + 1) % poses.length], local);
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _AthletePainter(
          pose: _poseAt(_controller.value),
          time: _controller.value,
        ),
      ),
    ),
  );
}

/// Dibuja a "Tuyu", un personaje deportista de estilo dibujo animado.
class _AthletePainter extends CustomPainter {
  _AthletePainter({required this.pose, required this.time});

  final Pose pose;

  /// Progreso de la animación (0..1), para pequeños detalles como la coleta.
  final double time;

  // Paleta del personaje.
  static const _outline = Color(0xFF1B163F);
  static const _skin = Color(0xFFFFD3B0);
  static const _hair = Color(0xFF6D4C41);
  static const _shirt = Color(0xFFFFC94D);
  static const _shorts = Color(0xFF7E6BD9);
  static const _shoe = Color(0xFF4FC3F7);
  static const _sole = Colors.white;
  static const _band = Color(0xFFFF6B8A);
  static const _cheek = Color(0xFFFF9AA2);

  // Proporciones (en "unidades"): cabeza grande para que sea simpático.
  static const _torsoLength = 2.4;
  static const _neck = 0.15;
  static const _headRadius = 1.0;
  static const _upperArm = 1.3;
  static const _forearm = 1.2;
  static const _thigh = 1.6;
  static const _shin = 1.6;

  static Offset _dir(double angle) => Offset(sin(angle), cos(angle));

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.height / 11;
    final groundY = size.height * 0.93;

    // ---- 1. Esqueleto con la cadera en (0, 0) ----
    final torsoUp = Offset(sin(pose.torso), -cos(pose.torso));
    final torsoSide = Offset(cos(pose.torso), sin(pose.torso));

    const hip = Offset.zero;
    final leftHip = hip - torsoSide * 0.35;
    final rightHip = hip + torsoSide * 0.35;
    final chest = hip + torsoUp * _torsoLength;
    final leftShoulder = chest - torsoSide * 0.55 - torsoUp * 0.25;
    final rightShoulder = chest + torsoSide * 0.55 - torsoUp * 0.25;
    final headCenter = chest + torsoUp * (_neck + _headRadius);

    final leftElbow = leftShoulder + _dir(pose.leftArm) * _upperArm;
    final leftHand = leftElbow + _dir(pose.leftForearm) * _forearm;
    final rightElbow = rightShoulder + _dir(pose.rightArm) * _upperArm;
    final rightHand = rightElbow + _dir(pose.rightForearm) * _forearm;

    final leftKnee = leftHip + _dir(pose.leftThigh) * _thigh;
    final leftFoot = leftKnee + _dir(pose.leftShin) * _shin;
    final rightKnee = rightHip + _dir(pose.rightThigh) * _thigh;
    final rightFoot = rightKnee + _dir(pose.rightShin) * _shin;

    // ---- 2. Apoya el pie más bajo en el suelo (menos el salto) ----
    final lowest = max(leftFoot.dy, rightFoot.dy) + 0.25; // + suela
    final origin = Offset(
      size.width / 2,
      groundY - (lowest + pose.lift) * unit,
    );
    Offset p(Offset o) => origin + o * unit;

    // ---- 3. Sombra y destellos de salto ----
    final shadowScale = (1 - pose.lift * 0.5).clamp(0.45, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, groundY + unit * 0.1),
        width: size.width * 0.42 * shadowScale,
        height: unit * 0.4 * shadowScale,
      ),
      Paint()..color = Colors.black.withValues(alpha: .28),
    );
    if (pose.lift > 0.15) {
      final alpha = ((pose.lift - 0.15) / 0.5).clamp(0.0, 1.0);
      for (final (dx, dy, s) in const [
        (-2.4, -0.6, 0.38),
        (2.3, -1.0, 0.3),
        (-1.8, -2.2, 0.22),
        (2.0, -2.6, 0.26),
      ]) {
        _sparkle(
          canvas,
          Offset(size.width / 2 + dx * unit, groundY + dy * unit),
          s * unit,
          const Color(0xFFFFE082).withValues(alpha: alpha),
        );
      }
    }

    // Pinceles con contorno.
    final outlineWidth = unit * 0.16;
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    void segment(Offset a, Offset b, Color color, double width) {
      canvas.drawLine(p(a), p(b), stroke(color, width * unit));
    }

    void outlinedSegment(Offset a, Offset b, Color color, double width) {
      canvas.drawLine(
        p(a),
        p(b),
        stroke(_outline, width * unit + outlineWidth * 2),
      );
      canvas.drawLine(p(a), p(b), stroke(color, width * unit));
    }

    void outlinedCircle(Offset c, double r, Color color) {
      canvas.drawCircle(p(c), r * unit + outlineWidth, Paint()..color = _outline);
      canvas.drawCircle(p(c), r * unit, Paint()..color = color);
    }

    // ---- 4. Piernas: muslo con pantalón corto, espinilla de piel ----
    const limb = 0.5;
    for (final (h, k, f, sign) in [
      (leftHip, leftKnee, leftFoot, -1.0),
      (rightHip, rightKnee, rightFoot, 1.0),
    ]) {
      final shortsEnd = Offset.lerp(h, k, 0.55)!;
      outlinedSegment(h, k, _skin, limb);
      outlinedSegment(k, f, _skin, limb);
      segment(h, shortsEnd, _shorts, limb + 0.16);
      // Zapatilla: suela blanca + parte de color, apuntando hacia fuera.
      final toe = f + Offset(0.32 * sign, 0.12);
      final heel = f + Offset(-0.12 * sign, 0.12);
      outlinedSegment(heel, toe, _sole, 0.42);
      segment(heel - const Offset(0, 0.1), toe - const Offset(0, 0.12), _shoe, 0.34);
    }
    // Pantalón corto (cintura).
    outlinedSegment(leftHip, rightHip, _shorts, 0.75);

    // ---- 5. Tronco: camiseta con estrella ----
    outlinedSegment(hip + torsoUp * 0.15, chest - torsoUp * 0.1, _shirt, 1.45);
    _star(
      canvas,
      p(hip + torsoUp * (_torsoLength * 0.55)),
      unit * 0.38,
      const Color(0xFFFF8A65),
      pose.torso,
    );

    // ---- 6. Brazos: manga corta, piel, muñequera y mano ----
    for (final (s, e, h) in [
      (leftShoulder, leftElbow, leftHand),
      (rightShoulder, rightElbow, rightHand),
    ]) {
      outlinedSegment(s, e, _skin, 0.44);
      outlinedSegment(e, h, _skin, 0.44);
      segment(s, Offset.lerp(s, e, 0.45)!, _shirt, 0.62);
      final wrist = Offset.lerp(e, h, 0.78)!;
      segment(wrist, Offset.lerp(e, h, 0.9)!, _band, 0.5);
      outlinedCircle(h, 0.3, _skin);
    }

    // ---- 7. Cabeza ----
    final head = p(headCenter);
    final r = _headRadius * unit;

    // Coleta que se balancea con el movimiento.
    // Sale del lado derecho de la cabeza y cuelga hacia abajo; al saltar
    // sube un poco, como si volara.
    final sway = sin(time * 4 * pi) * 0.25 + pose.lift * 0.9 - pose.torso;
    final tailBase =
        headCenter + _dir(pi * 0.72 - pose.torso) * (_headRadius * 0.95);
    final tailMid = tailBase + _dir(1.2 + sway) * 0.45;
    final tailTip = tailMid + _dir(0.5 + sway) * 0.55;
    outlinedSegment(tailBase, tailMid, _hair, 0.5);
    outlinedSegment(tailMid, tailTip, _hair, 0.42);
    outlinedCircle(tailBase, 0.2, _band);

    // Cara.
    canvas.drawCircle(head, r + outlineWidth, Paint()..color = _outline);
    canvas.drawCircle(head, r, Paint()..color = _skin);

    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(pose.torso);

    // Pelo (mitad de arriba) con flequillo.
    final hairPath = Path()
      ..addArc(
        Rect.fromCircle(center: Offset.zero, radius: r),
        pi * 1.05,
        pi * 0.9,
      )
      ..quadraticBezierTo(r * 0.55, -r * 0.15, r * 0.15, -r * 0.35)
      ..quadraticBezierTo(-r * 0.2, -r * 0.1, -r * 0.6, -r * 0.3)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = _hair);

    // Cinta deportiva.
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.92),
      pi * 1.12,
      pi * 0.76,
      false,
      stroke(_band, r * 0.2),
    );

    // Ojos grandes con brillo; se cierran "felices" en lo alto del salto.
    final happy = pose.lift > 0.45;
    for (final side in [-1.0, 1.0]) {
      final eye = Offset(side * r * 0.36, r * 0.12);
      if (happy) {
        canvas.drawArc(
          Rect.fromCenter(center: eye, width: r * 0.3, height: r * 0.26),
          pi,
          pi,
          false,
          stroke(_outline, r * 0.09),
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: r * 0.22, height: r * 0.3),
          Paint()..color = _outline,
        );
        canvas.drawCircle(
          eye + Offset(r * 0.04, -r * 0.06),
          r * 0.05,
          Paint()..color = Colors.white,
        );
      }
      // Mejillas.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * r * 0.58, r * 0.4),
          width: r * 0.28,
          height: r * 0.16,
        ),
        Paint()..color = _cheek.withValues(alpha: .8),
      );
    }

    // Boca abierta sonriente.
    final mouth = Path()
      ..moveTo(-r * 0.2, r * 0.42)
      ..quadraticBezierTo(0, r * 0.78, r * 0.2, r * 0.42)
      ..close();
    canvas.drawPath(mouth, Paint()..color = _outline);
    canvas.drawCircle(
      Offset(0, r * 0.58),
      r * 0.07,
      Paint()..color = const Color(0xFFFF7A8A),
    );
    canvas.restore();
  }

  void _star(Canvas canvas, Offset c, double r, Color color, double angle) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + angle + i * pi / 5;
      final point = c + Offset(cos(a), sin(a)) * radius;
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AthletePainter oldDelegate) =>
      oldDelegate.pose != pose || oldDelegate.time != time;
}
