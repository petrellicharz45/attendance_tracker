import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/appearance_repository_impl.dart';
import '../../domain/entities/appearance_config.dart';

class AppearancePage extends StatefulWidget {
  const AppearancePage({super.key});

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  final _repo = AppearanceRepositoryImpl();
  late TextEditingController _name;
  late TextEditingController _tag;

  @override
  void initState() {
    super.initState();
    final c = _repo.current;
    _name = TextEditingController(text: c.appName);
    _tag = TextEditingController(text: c.tagline);
  }

  @override
  void dispose() {
    _name.dispose();
    _tag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Appearance',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text)),
        const SizedBox(height: 12),
        TextField(
          controller: _name,
          style: TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            labelText: 'App name',
            labelStyle: TextStyle(color: AppColors.muted),
          ),
        ),
        TextField(
          controller: _tag,
          style: TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            labelText: 'Tagline',
            labelStyle: TextStyle(color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () async {
            await _repo.save(AppearanceConfig(
              appName: _name.text,
              tagline: _tag.text,
            ));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved')),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
