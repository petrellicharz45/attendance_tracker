import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/appearance_repository_impl.dart';
import '../widgets/brand_logo.dart';
import '../widgets/card.dart';
import '../widgets/section_title.dart';

class AppearancePage extends StatefulWidget {
  const AppearancePage({super.key});

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  final _repo = AppearanceRepositoryImpl();
  late TextEditingController _name;
  late TextEditingController _tag;
  bool _saving = false;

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
        const SectionTitle('Appearance'),
        const SizedBox(height: 6),
        Text(
          'Adjust the product name and tagline used across the app.',
          style: TextStyle(fontSize: 13, color: AppColors.textSub),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandLogo(logoUrl: _repo.current.logoUrl, width: 126, height: 30),
              const SizedBox(height: 18),
              Text(
                _name.text.trim().isEmpty ? _repo.current.appName : _name.text,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _tag.text.trim().isEmpty ? _repo.current.tagline : _tag.text,
                style: TextStyle(color: AppColors.textSub, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              TextField(
                controller: _name,
                style: TextStyle(color: AppColors.text),
                decoration: InputDecoration(
                  labelText: 'App name',
                  labelStyle: TextStyle(color: AppColors.muted),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _tag,
                style: TextStyle(color: AppColors.text),
                decoration: InputDecoration(
                  labelText: 'Tagline',
                  labelStyle: TextStyle(color: AppColors.muted),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    final current = _repo.current;
                    await _repo.save(
                      current.copyWith(
                        appName: _name.text.trim().isEmpty
                            ? current.appName
                            : _name.text.trim(),
                        tagline: _tag.text.trim().isEmpty
                            ? current.tagline
                            : _tag.text.trim(),
                      ),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Appearance saved to Firebase'),
                        ),
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not save appearance settings'),
                        ),
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() => _saving = false);
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
