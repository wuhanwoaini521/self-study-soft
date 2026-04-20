import 'package:flutter/material.dart';

class ModuleHeader extends StatelessWidget {
  const ModuleHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFD4F1CC),
            border: Border.all(color: const Color(0xFF221B3A), width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0xFF221B3A), offset: Offset(4, 4)),
            ],
          ),
          child: Text(
            'PIXEL MODE',
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: const Color(0xFF221B3A),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: const Color(0xFF221B3A),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF4FBEF),
            border: Border.all(color: const Color(0xFF221B3A), width: 3),
          ),
          child: Text(
            subtitle,
            style: textTheme.titleMedium?.copyWith(
              height: 1.35,
              color: const Color(0xFF221B3A),
            ),
          ),
        ),
      ],
    );
  }
}

class FeatureChip extends StatelessWidget {
  const FeatureChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      avatar: Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: Color(0xFF8ED9A8),
          border: Border.fromBorderSide(
            BorderSide(color: Color(0xFF221B3A), width: 2),
          ),
        ),
      ),
    );
  }
}
