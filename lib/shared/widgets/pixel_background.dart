import 'package:flutter/material.dart';

class PixelBackground extends StatelessWidget {
  const PixelBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PixelPainter(), child: child);
  }
}

class _PixelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF8EF0FF),
    );

    const blocks = [
      _PixelBlock(28, 26, 72, 72, Color(0xFFFFE15C)),
      _PixelBlock(138, 48, 34, 34, Color(0xFFFF67B3)),
      _PixelBlock(220, 20, 58, 58, Color(0xFF66F7B0)),
      _PixelBlock(26, 160, 46, 46, Color(0xFF6955F8)),
      _PixelBlock(280, 130, 94, 94, Color(0xFFFFA84F)),
      _PixelBlock(94, 240, 54, 54, Color(0xFFFF67B3)),
      _PixelBlock(250, 280, 42, 42, Color(0xFFC8FF65)),
      _PixelBlock(22, 320, 84, 84, Color(0xFFFFF0B3)),
      _PixelBlock(174, 400, 52, 52, Color(0xFF66F7B0)),
      _PixelBlock(310, 470, 72, 72, Color(0xFFFFE15C)),
    ];

    for (final block in blocks) {
      _paintPixelBlock(canvas, size, block);
    }
  }

  void _paintPixelBlock(Canvas canvas, Size size, _PixelBlock block) {
    final dx = block.x % (size.width + 80);
    final dy = block.y % (size.height + 120);
    final rect = Rect.fromLTWH(
      dx.toDouble(),
      dy.toDouble(),
      block.width.toDouble(),
      block.height.toDouble(),
    );
    final fill = Paint()..color = block.color.withValues(alpha: 0.28);
    final stroke = Paint()
      ..color = const Color(0xFF221B3A).withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRect(rect, fill);
    canvas.drawRect(rect, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PixelBlock {
  const _PixelBlock(this.x, this.y, this.width, this.height, this.color);

  final int x;
  final int y;
  final int width;
  final int height;
  final Color color;
}
