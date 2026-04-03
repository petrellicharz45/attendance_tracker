import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'avatar.dart';

class CheckInHeader extends StatelessWidget {
  final String agentName;
  final String shop;
  final String region;

  const CheckInHeader({
    super.key,
    required this.agentName,
    required this.shop,
    required this.region,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(name: agentName, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                agentName,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              Text(
                '$shop · $region',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSub,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

