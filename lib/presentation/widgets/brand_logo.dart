import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme.dart';
import '../../domain/entities/appearance_config.dart';

class BrandLogo extends StatelessWidget {
  final String? logoUrl;
  final double width;
  final double height;

  const BrandLogo({super.key, this.logoUrl, this.width = 94, this.height = 22});

  @override
  Widget build(BuildContext context) {
    final resolved = (logoUrl == null || logoUrl!.trim().isEmpty)
        ? AppearanceConfig.defaultLogoAsset
        : logoUrl!.trim();

    if (resolved.startsWith('http') &&
        resolved.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        resolved,
        width: width,
        height: height,
        placeholderBuilder: (_) => _fallback(),
      );
    }

    if (resolved.startsWith('http')) {
      return Image.network(
        resolved,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    }

    if (resolved.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(resolved, width: width, height: height);
    }

    return Image.asset(
      resolved,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [AppColors.accent, Color(0xFF4FB848)],
        ),
      ),
      alignment: Alignment.center,
      child: const Text(
        'M',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
    );
  }
}
