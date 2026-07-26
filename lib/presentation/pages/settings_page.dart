import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/settings_repository_impl.dart';
import '../../domain/entities/operational_settings.dart';
import '../widgets/card.dart';
import '../widgets/section_title.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _repo = SettingsRepositoryImpl();
  bool notify = true;
  bool geoStrict = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _repo.load().then((settings) {
      if (!mounted) return;
      setState(() {
        notify = settings.notifyEnabled;
        geoStrict = settings.strictGeofence;
        _loading = false;
      });
    });
  }

  Future<void> _saveSettings() async {
    final settings = OperationalSettings(
      notifyEnabled: notify,
      strictGeofence: geoStrict,
      geofenceRadiusMeters: geoStrict ? 8 : 25,
    );
    await _repo.save(settings);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle('Operational settings'),
        const SizedBox(height: 6),
        Text(
          'Tune geofence strictness and alert behavior for field operations.',
          style: TextStyle(fontSize: 13, color: AppColors.textSub),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Push notifications',
                  style: TextStyle(color: AppColors.text),
                ),
                subtitle: Text(
                  'Notify managers about leave, exceptions, and live breaches.',
                  style: TextStyle(color: AppColors.textSub, fontSize: 11),
                ),
                value: notify,
                onChanged: (v) async {
                  setState(() => notify = v);
                  await _saveSettings();
                },
              ),
              const Divider(color: AppColors.border, height: 22),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Strict geofence',
                  style: TextStyle(color: AppColors.text),
                ),
                subtitle: Text(
                  'Use a tight 8m radius instead of the relaxed 25m mode.',
                  style: TextStyle(color: AppColors.textSub, fontSize: 11),
                ),
                value: geoStrict,
                onChanged: (v) async {
                  setState(() => geoStrict = v);
                  await _saveSettings();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Text(
            geoStrict ? 'Geofence radius: 8m' : 'Geofence radius: 25m',
            style: TextStyle(color: AppColors.textSub, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
