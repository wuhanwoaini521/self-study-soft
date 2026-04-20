import 'package:flutter/material.dart';

class PixelPanel extends StatelessWidget {
  const PixelPanel({
    super.key,
    required this.child,
    this.color = const Color(0xFFF4FBEF),
    this.padding = const EdgeInsets.all(16),
    this.shadowOffset = const Offset(6, 6),
    this.borderWidth = 4,
    this.margin,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final Offset shadowOffset;
  final double borderWidth;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFF221B3A), width: borderWidth),
        boxShadow: [
          BoxShadow(color: const Color(0xFF221B3A), offset: shadowOffset),
        ],
      ),
      child: child,
    );

    if (margin == null) return panel;
    return Padding(padding: margin!, child: panel);
  }
}

class PixelBadge extends StatelessWidget {
  const PixelBadge({
    super.key,
    required this.label,
    this.color = const Color(0xFFD4F1CC),
    this.textColor = const Color(0xFF221B3A),
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFF221B3A), width: 3),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class PixelDialogTitle extends StatelessWidget {
  const PixelDialogTitle({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: const Color(0xFF221B3A), width: 3),
          ),
          child: Icon(icon, color: const Color(0xFF221B3A)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: const Color(0xFF221B3A),
            ),
          ),
        ),
      ],
    );
  }
}
