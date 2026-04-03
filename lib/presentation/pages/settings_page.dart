import 'package:flutter/material.dart';
import '../../core/theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notify = true;
  bool geoStrict = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text)),
        SwitchListTile(
          title: Text('Push notifications', style: TextStyle(color: AppColors.text)),
          value: notify,
          onChanged: (v) => setState(() => notify = v),
        ),
        SwitchListTile(
          title: Text('Strict 8m geofence', style: TextStyle(color: AppColors.text)),
          value: geoStrict,
          onChanged: (v) => setState(() => geoStrict = v),
        ),
      ],
    );
  }
}
