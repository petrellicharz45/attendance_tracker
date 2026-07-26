import 'package:flutter/material.dart';
import '../../core/theme.dart';

String initials(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '--';
  final parts = trimmed.split(RegExp(r'\s+'));
  final raw = parts.map((p) => p.isNotEmpty ? p[0] : '').join();
  final safe = raw.isEmpty
      ? trimmed[0]
      : raw.length >= 2
      ? raw.substring(0, 2)
      : raw;
  return safe.toUpperCase();
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const Avatar({
    required this.name,
    this.size = 36,
    this.color = AppColors.accent,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size / 2),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initials(name),
        style: TextStyle(
          fontSize: size * 0.32,
          fontWeight: FontWeight.w800,
          color: color,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
