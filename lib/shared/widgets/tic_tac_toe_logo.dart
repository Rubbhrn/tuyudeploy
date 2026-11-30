import 'package:flutter/material.dart';

/// Logo del tres en raya: un tablero 3x3 con equis y círculos.
class TicTacToeLogo extends StatelessWidget {
  const TicTacToeLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Tres en raya',
    child: SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _TicTacToeLogoPainter()),
    ),
  );
}

class _TicTacToeLogoPainter extends CustomPainter {
  const _TicTacToeLogoPainter();

  static const _cross = Color(0xFFFF6B8A);
  static const _circle = Color(0xFF4FC3F7);

  // Partida dibujada: las X ganan en diagonal.
  static const _board = ['X', '', 'O', '', 'X', 'O', 'O', '', 'X'];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final cell = s / 3;

    // Rejilla.
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..strokeWidth = s * .055
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < 3; i++) {
      final d = cell * i;
      canvas.drawLine(Offset(d, s * .04), Offset(d, s * .96), grid);
      canvas.drawLine(Offset(s * .04, d), Offset(s * .96, d), grid);
    }

    // Fichas.
    final pad = cell * .24;
    for (var i = 0; i < 9; i++) {
      final mark = _board[i];
      if (mark.isEmpty) continue;
      final rect = Rect.fromLTWH(
        (i % 3) * cell + pad,
        (i ~/ 3) * cell + pad,
        cell - pad * 2,
        cell - pad * 2,
      );
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .07
        ..strokeCap = StrokeCap.round
        ..color = mark == 'X' ? _cross : _circle;
      if (mark == 'X') {
        canvas.drawLine(rect.topLeft, rect.bottomRight, paint);
        canvas.drawLine(rect.topRight, rect.bottomLeft, paint);
      } else {
        canvas.drawOval(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
