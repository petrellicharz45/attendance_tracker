import 'package:flutter/material.dart';
import '../../core/theme.dart';

class ScorePill extends StatelessWidget {
  final int score;

  const ScorePill({required this.score, super.key});

  @override
  Widget build(BuildContext context) {
    final c = score >= 100
        ? AppColors.green
        : score >= 50
            ? AppColors.yellow
            : AppColors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: c.withOpacity(0.10),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: c.withOpacity(0.25)),
      ),
      child: Text(
        '$score%',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 11,
          color: c,
        ),
      ),
    );
  }
}

