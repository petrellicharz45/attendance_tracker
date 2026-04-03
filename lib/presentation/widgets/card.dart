import 'package:flutter/material.dart';
import '../../core/theme.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final BoxDecoration? decoration;

  const AppCard({required this.child, this.padding, this.onTap, this.decoration, super.key});

  @override
  Widget build(BuildContext context) {
    final body = Container(
      decoration: decoration ??
          BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
      padding: padding ?? const EdgeInsets.all(18),
      child: child,
    );
    if (onTap == null) return body;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: body,
    );
  }
}
