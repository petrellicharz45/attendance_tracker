import 'package:flutter/material.dart';
import '../../core/app_role.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/appearance_repository_impl.dart';
import '../../data/user_repository_impl.dart';
import '../widgets/brand_logo.dart';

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
  final _users = UserRepositoryImpl();

  Future<void> _handleLogin() async {
    setState(() {
      _error = '';
      _loading = true;
    });

    final phone = _phoneController.text.trim();
    final pin = _pinController.text.trim();
    final acc = await _users.authenticate(phone, pin);
    if (acc == null) {
      setState(() {
        _error = 'Invalid phone or PIN.';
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
    final branding = AppearanceRepositoryImpl().current;

    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: -160,
            right: -100,
            child: Container(
              width: 360,
              height: 360,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.accentGlow, Colors.transparent],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(28),
              constraints: const BoxConstraints(maxWidth: 390),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 36,
                    offset: Offset(0, 20),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BrandLogo(logoUrl: branding.logoUrl, width: 126, height: 30),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentGlow,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: AppColors.borderHi),
                    ),
                    child: const Text(
                      'Field Operations',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    branding.appName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
                      height: 1.1,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Real-time attendance, live presence, and field team visibility for M-KOPA operations.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSub,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      hintText: '0701234001',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'PIN',
                      hintText: '1234',
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _error,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _handleLogin,
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text('Continue'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    branding.tagline,
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
