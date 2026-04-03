import 'package:flutter/material.dart';
import '../../core/app_role.dart';
import '../../core/demo_accounts.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController(text: '0701234001');
  final _pinController = TextEditingController();
  String _error = '';
  bool _loading = false;
  final _agents = AgentRepositoryImpl();

  Future<void> _handleLogin() async {
    setState(() {
      _error = '';
      _loading = true;
    });

    final phone = _phoneController.text.trim();
    final pin = _pinController.text.trim();
    final acc = matchAccount(phone, pin);
    if (acc == null) {
      setState(() {
        _error =
            'Invalid. SC: 0701234001 · TL: 0701234010 · Admin: 0701234020 · SA: 0701234030 / 1234';
      });
    } else {
      AppSession.login(acc);
      if (!mounted) return;
      switch (acc.role) {
        case AppRole.stockController:
          final agent = await _agents.getByPhone(phone);
          if (agent == null) {
            setState(() {
              _error = 'Agent not found for this phone.';
              _loading = false;
            });
            return;
          }
          if (!mounted) return;
          Navigator.pushReplacementNamed(
            context,
            '/sc-home',
            arguments: {
              'name': agent.name,
              'shop': agent.shop,
              'region': agent.region,
              'agentId': agent.id,
            },
          );
          break;
        case AppRole.teamLead:
          Navigator.pushReplacementNamed(context, '/tl-shell');
          break;
        case AppRole.admin:
          Navigator.pushReplacementNamed(context, '/admin-shell');
          break;
        case AppRole.superAdmin:
          Navigator.pushReplacementNamed(context, '/sa-shell');
          break;
      }
    }

    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: true,
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MKOPA Attendance Tracker',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'StockTrack',
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              Text(
                'Login as Stock Controller',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone',
                  hintText: '0701234001',
                  labelStyle: TextStyle(color: AppColors.muted, fontSize: 12),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.accent),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'PIN',
                  hintText: '1234',
                  labelStyle: TextStyle(color: AppColors.muted, fontSize: 12),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.accent),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error,
                    style: TextStyle(fontSize: 11, color: AppColors.red),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

