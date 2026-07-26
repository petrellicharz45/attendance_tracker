import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/appearance_config.dart';
import '../domain/repositories/appearance_repository.dart';

class AppearanceRepositoryImpl implements AppearanceRepository {
  AppearanceRepositoryImpl._();
  static final AppearanceRepositoryImpl instance = AppearanceRepositoryImpl._();
  factory AppearanceRepositoryImpl() => instance;

  static const _defaultAccent = Color(0xFFF97316);

  AppearanceConfig _c = const AppearanceConfig();

  @override
  AppearanceConfig get current => _c;

  @override
  Future<void> load() async {
    if (!FirebaseBootstrap.isSupportedPlatform) return;

    try {
      final snap = await FirebaseFirestore.instance
          .collection('settings')
          .doc('appearance')
          .get();

      final data = snap.data();
      if (data == null) {
        await save(_c);
        return;
      }

      _c = AppearanceConfig(
        bgType: _stringOr(data['bgType'], fallback: _c.bgType),
        bgValue: _stringOr(data['bgValue'], fallback: _c.bgValue),
        logoUrl: _stringOr(data['logoUrl'], fallback: _c.logoUrl),
        appName: _stringOr(data['appName'], fallback: _c.appName),
        tagline: _stringOr(data['tagline'], fallback: _c.tagline),
        accent: _colorOr(
          data['accent'] ?? data['accentHex'] ?? data['primaryColor'],
        ),
      );
    } catch (_) {
      // Keep local defaults when remote config is unavailable.
    }
  }

  @override
  Future<void> save(AppearanceConfig c) async {
    _c = c;

    if (!FirebaseBootstrap.isSupportedPlatform) return;

    await FirebaseFirestore.instance
        .collection('settings')
        .doc('appearance')
        .set({
          'bgType': c.bgType,
          'bgValue': c.bgValue,
          'logoUrl': c.logoUrl,
          'appName': c.appName,
          'tagline': c.tagline,
          'accentHex': _toHex(c.accent),
        }, SetOptions(merge: true));
  }

  String _stringOr(dynamic value, {required String fallback}) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  Color _colorOr(dynamic value) {
    if (value is int) return Color(value);

    if (value is String) {
      final hex = value.trim().replaceFirst('#', '');
      final normalized = hex.length == 6 ? 'FF$hex' : hex;
      final parsed = int.tryParse(normalized, radix: 16);
      if (parsed != null) return Color(parsed);
    }

    return _defaultAccent;
  }

  String _toHex(Color color) {
    final argb = color.toARGB32().toRadixString(16).padLeft(8, '0');
    return '#${argb.substring(2).toUpperCase()}';
  }
}
