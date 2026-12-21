import 'package:flutter/material.dart';

/// Renders a crisp QR Code directly from the backend-generated binary matrix.
class QrMatrixView extends StatelessWidget {
  const QrMatrixView({
    super.key,
    required this.matrix,
    this.size = 210,
    this.darkColor = const Color(0xFF0F172A),
    this.lightColor = Colors.white,
  });

  final List<List<int>> matrix;
  final double size;
  final Color darkColor;
  final Color lightColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDAD6C8)),
      ),
      child: CustomPaint(
        painter: _QrMatrixPainter(
          matrix: matrix,
          darkColor: darkColor,
          lightColor: lightColor,
        ),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter({
    required this.matrix,
    required this.darkColor,
    required this.lightColor,
  });

  final List<List<int>> matrix;
  final Color darkColor;
  final Color lightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final int count = matrix.length;
    if (count == 0) return;

    final Paint bgPaint = Paint()..color = lightColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final double cellSize = size.width / count;
    final Paint fgPaint = Paint()..color = darkColor;

    for (int y = 0; y < count; y++) {
      final List<int> row = matrix[y];
      for (int x = 0; x < row.length; x++) {
        if (row[x] == 1) {
          canvas.drawRect(
            Rect.fromLTWH(
              x * cellSize,
              y * cellSize,
              cellSize + 0.3,
              cellSize + 0.3,
            ),
            fgPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.matrix != matrix;
}
