import 'package:flutter/material.dart';

class Pill extends StatelessWidget {
  final String label;
  final Color color;
  final bool small;

  const Pill({
    required this.label,
    required this.color,
    this.small = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: small ? 1 : 2,
        horizontal: small ? 6 : 9,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: small ? 9 : 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.06,
          color: color,
        ),
      ),
    );
  }
}
