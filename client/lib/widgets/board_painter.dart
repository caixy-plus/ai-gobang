import 'package:flutter/material.dart';
import '../models/stone_color.dart';

class BoardPainter extends CustomPainter {
  final List<List<StoneColor?>> board;
  final List<Map<String, dynamic>>? aiHints;

  BoardPainter({required this.board, this.aiHints});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final double cellSize = size.width / 19;
    final double padding = cellSize / 2;

    // Background
    paint.color = const Color(0xFFDCB35C);
    canvas.drawRect(Offset.zero & size, paint);

    // Grid lines
    paint.color = Colors.black87;
    paint.strokeWidth = 1;
    for (int i = 0; i < 19; i++) {
      final offset = padding + i * cellSize;
      canvas.drawLine(Offset(padding, offset), Offset(size.width - padding, offset), paint);
      canvas.drawLine(Offset(offset, padding), Offset(offset, size.height - padding), paint);
    }

    // Star points
    paint.color = Colors.black;
    final starPts = [3, 9, 15];
    for (final r in starPts) {
      for (final c in starPts) {
        final center = Offset(padding + c * cellSize, padding + r * cellSize);
        canvas.drawCircle(center, cellSize * 0.12, paint);
      }
    }

    // Stones
    for (int y = 0; y < 19; y++) {
      for (int x = 0; x < 19; x++) {
        final stone = board[y][x];
        if (stone == null) continue;
        final center = Offset(padding + x * cellSize, padding + y * cellSize);
        paint.color = stone == StoneColor.black ? Colors.black : Colors.white;
        paint.style = PaintingStyle.fill;
        canvas.drawCircle(center, cellSize * 0.45, paint);
        // Shadow/border for white stones
        if (stone == StoneColor.white) {
          paint.color = Colors.black26;
          paint.style = PaintingStyle.stroke;
          paint.strokeWidth = 1;
          canvas.drawCircle(center, cellSize * 0.45, paint);
        }
      }
    }

    // AI hints
    if (aiHints != null) {
      for (final hint in aiHints!) {
        final x = hint['x'] as int;
        final y = hint['y'] as int;
        final winrate = (hint['winrate'] as num).toDouble();
        final center = Offset(padding + x * cellSize, padding + y * cellSize);
        paint.color = Colors.blue.withValues(alpha: 0.4 + winrate * 0.4);
        paint.style = PaintingStyle.fill;
        canvas.drawCircle(center, cellSize * 0.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter old) {
    return true;
  }
}
