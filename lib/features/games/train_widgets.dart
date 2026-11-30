import 'package:flutter/material.dart';

import '../../core/models/emotion.dart';
import '../../shared/widgets/emotion_picture.dart';

const _ink = Color(0xFF1B163F);

/// Tren completo: locomotora + vagones repartidos en filas de [perRow],
/// cada fila sobre su propia vía.
class EmotionTrain extends StatelessWidget {
  const EmotionTrain({
    super.key,
    required this.wagonCount,
    required this.wagonBuilder,
    this.perRow = 3,
  });

  final int wagonCount;
  final int perRow;

  /// Construye el vagón de la posición dada (0..wagonCount-1).
  final Widget Function(BuildContext context, int position) wagonBuilder;

  static const gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final rows = (wagonCount / perRow).ceil();
    return Column(
      children: [
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: row == 0
                    ? const TrainLocomotive()
                    : const SizedBox.shrink(),
              ),
              for (var i = 0; i < perRow; i++) ...[
                const SizedBox(width: gap),
                Expanded(
                  child: row * perRow + i < wagonCount
                      ? wagonBuilder(context, row * perRow + i)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          const SizedBox(
            height: 10,
            width: double.infinity,
            child: CustomPaint(painter: _TrackPainter()),
          ),
        ],
      ],
    );
  }
}

/// Un vagón con techo, ventana (donde viaja la emoción), placa y ruedas.
class TrainWagon extends StatelessWidget {
  const TrainWagon({
    super.key,
    required this.number,
    required this.color,
    this.emotion,
    this.highlight,
    this.onTap,
  });

  final int number;
  final Color color;

  /// Emoción visible en la ventana; null = ventana tapada con "?".
  final Emotion? emotion;

  /// Borde de color para marcar acierto / fallo.
  final Color? highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final dark = Color.lerp(color, Colors.black, .3)!;
      final shown = emotion;
      return GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Techo.
                Container(
                  height: w * .1,
                  margin: EdgeInsets.symmetric(horizontal: w * .04),
                  decoration: BoxDecoration(
                    color: dark,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(w * .08),
                    ),
                    border: Border.all(color: _ink, width: 1.5),
                  ),
                ),
                // Carrocería.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: w,
                  height: w * .95,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(w * .1),
                    border: Border.all(
                      color: highlight ?? _ink,
                      width: highlight != null ? 4 : 1.5,
                    ),
                    boxShadow: highlight != null
                        ? [
                            BoxShadow(
                              color: highlight!.withValues(alpha: .6),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      // Ventana.
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: EdgeInsets.fromLTRB(
                            w * .1,
                            w * .1,
                            w * .1,
                            w * .04,
                          ),
                          decoration: BoxDecoration(
                            color: shown != null
                                ? Color.lerp(
                                    const Color(0xFFFFF8E1),
                                    shown.color,
                                    .25,
                                  )
                                : const Color(0xFF2A2456),
                            borderRadius: BorderRadius.circular(w * .08),
                            border: Border.all(color: _ink, width: 2),
                          ),
                          child: Center(
                            child: shown != null
                                ? EmotionPicture(emotion: shown, size: w * .5)
                                : Text(
                                    '?',
                                    style: TextStyle(
                                      fontSize: w * .32,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white70,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      // Placa con el número o el nombre.
                      Padding(
                        padding: EdgeInsets.only(bottom: w * .05),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * .08,
                            vertical: 1,
                          ),
                          constraints: BoxConstraints(maxWidth: w * .86),
                          decoration: BoxDecoration(
                            color: dark,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              shown?.name ?? '$number',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: w * .14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Ruedas.
                SizedBox(
                  height: w * .14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Wheel(size: w * .26),
                      _Wheel(size: w * .26),
                    ],
                  ),
                ),
              ],
            ),
            // Enganche con el vagón (o locomotora) de la izquierda.
            Positioned(
              left: -EmotionTrain.gap - 1,
              top: w * .1 + w * .62,
              child: Container(
                width: EmotionTrain.gap + 2,
                height: 5,
                color: _ink,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Locomotora mirando hacia la izquierda, con chimenea y humo.
class TrainLocomotive extends StatelessWidget {
  const TrainLocomotive({super.key});

  static const _cab = Color(0xFFE53935);
  static const _boiler = Color(0xFF3949AB);
  static const _gold = Color(0xFFFFD54F);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      // Misma altura total que un vagón: techo + carrocería + ruedas.
      final h = w * (.1 + .95 + .14);
      final body = w * (.1 + .95);
      BoxDecoration deco(Color c, {double r = 6}) => BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: _ink, width: 1.5),
      );
      return SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Humo.
            Positioned(
              left: w * .02,
              top: -w * .28,
              child: Text('💨', style: TextStyle(fontSize: w * .26)),
            ),
            // Chimenea.
            Positioned(
              left: w * .12,
              top: body * .12,
              width: w * .16,
              height: body * .32,
              child: Container(decoration: deco(const Color(0xFF37474F))),
            ),
            // Caldera.
            Positioned(
              left: w * .02,
              top: body * .4,
              width: w * .6,
              height: body * .6,
              child: Container(
                decoration: deco(_boiler, r: w * .12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(width: w * .05, color: _gold),
                    Container(width: w * .05, color: _gold),
                  ],
                ),
              ),
            ),
            // Faro.
            Positioned(
              left: -w * .02,
              top: body * .52,
              child: Container(
                width: w * .14,
                height: w * .14,
                decoration: BoxDecoration(
                  color: _gold,
                  shape: BoxShape.circle,
                  border: Border.all(color: _ink, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: _gold.withValues(alpha: .7),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),
            // Cabina.
            Positioned(
              right: 0,
              top: body * .08,
              width: w * .46,
              height: body * .92,
              child: Container(
                decoration: deco(_cab, r: w * .08),
                child: Align(
                  alignment: const Alignment(0, -.5),
                  child: Container(
                    width: w * .26,
                    height: w * .26,
                    decoration: deco(const Color(0xFFFFF8E1), r: w * .05),
                    child: Center(
                      child: Text('🙂', style: TextStyle(fontSize: w * .16)),
                    ),
                  ),
                ),
              ),
            ),
            // Techo de la cabina.
            Positioned(
              right: -w * .03,
              top: 0,
              width: w * .52,
              height: body * .12,
              child: Container(decoration: deco(const Color(0xFFB71C1C))),
            ),
            // Ruedas.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: w * .14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Wheel(size: w * .22),
                  _Wheel(size: w * .22),
                  _Wheel(size: w * .3),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Wheel extends StatelessWidget {
  const _Wheel({required this.size});
  final double size;

  @override
  // La rueda sobresale por arriba hacia la carrocería, como en un tren real.
  Widget build(BuildContext context) => SizedBox(
    width: size,
    child: OverflowBox(
      maxHeight: size,
      maxWidth: size,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF37345C),
          shape: BoxShape.circle,
          border: Border.all(color: _ink, width: 2),
        ),
        child: Center(
          child: Container(
            width: size * .35,
            height: size * .35,
            decoration: const BoxDecoration(
              color: Color(0xFFB0BEC5),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Vía: dos raíles con traviesas de madera.
class _TrackPainter extends CustomPainter {
  const _TrackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sleeper = Paint()..color = const Color(0xFF8D6E63);
    for (var x = 4.0; x < size.width; x += 16) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, 8, size.height),
          const Radius.circular(2),
        ),
        sleeper,
      );
    }
    final rail = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(0, size.height * .3),
      Offset(size.width, size.height * .3),
      rail,
    );
    canvas.drawLine(
      Offset(0, size.height * .75),
      Offset(size.width, size.height * .75),
      rail,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
