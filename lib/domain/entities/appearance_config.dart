import 'package:flutter/material.dart';

class AppearanceConfig {
  final String bgType;
  final String bgValue;
  final String logoUrl;
  final String appName;
  final String tagline;
  final Color accent;

  const AppearanceConfig({
    this.bgType = 'solid',
    this.bgValue = '',
    this.logoUrl = '',
    this.appName = 'MKOPA Attendance Tracker',
    this.tagline = 'StockTrack',
    this.accent = const Color(0xFFF97316),
  });

  AppearanceConfig copyWith({
    String? bgType,
    String? bgValue,
    String? logoUrl,
    String? appName,
    String? tagline,
    Color? accent,
  }) {
    return AppearanceConfig(
      bgType: bgType ?? this.bgType,
      bgValue: bgValue ?? this.bgValue,
      logoUrl: logoUrl ?? this.logoUrl,
      appName: appName ?? this.appName,
      tagline: tagline ?? this.tagline,
      accent: accent ?? this.accent,
    );
  }
}
