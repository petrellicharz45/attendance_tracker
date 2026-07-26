import 'package:flutter/material.dart';
import '../widgets/modal.dart';
import '../widgets/checkin_header.dart';
import '../widgets/checkin_steps.dart';
import '../../core/theme.dart';
import '../../core/biometric_service.dart';
import '../../core/location_service.dart';
import '../../domain/entities/exception.dart';
import '../../data/exception_repository_impl.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../../data/audit_repository_impl.dart';
import '../../data/presence_repository_impl.dart';
import '../../core/session.dart';
import '../../core/live_monitor_service.dart';

class CheckInScreen extends StatefulWidget {
  final String agentName;
  final String shop;
  final String region;
  final int agentId;

  const CheckInScreen({
    required this.agentName,
    required this.shop,
    required this.region,
    required this.agentId,
    super.key,
  });

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

enum GeoStage { checking, ok, fail }

class _CheckInScreenState extends State<CheckInScreen> {
  String step = 'geo'; // geo, selfie, fingerprint, done
  bool selfieOk = false;
  bool fingerprintOk = false;
  String errorMsg = '';
  int? geoDistance;
  GeoStage geoStage = GeoStage.checking;
  String checkinTimeText = '';
  bool late = false;

  final _biometric = BiometricService();
  final _location = LocationService();
  final _exceptions = ExceptionRepositoryImpl();
  final _agents = AgentRepositoryImpl();
  final _presence = PresenceRepositoryImpl();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runGeoCheck());
  }

  Future<void> _runGeoCheck() async {
    setState(() {
      errorMsg = '';
      geoStage = GeoStage.checking;
      geoDistance = null;
    });
    final res = await _location.checkWithinRadius(shopName: widget.shop);
    if (res.ok) {
      setState(() {
        geoStage = GeoStage.ok;
        geoDistance = res.distanceMeters;
      });
    } else {
      final agent = await _agents.getByName(widget.agentName);
      final now = DateTime.now();
      await _exceptions.addException(
        ExceptionRecord(
          id: DateTime.now().millisecondsSinceEpoch,
          scId: agent?.id ?? 0,
          scName: widget.agentName,
          shop: widget.shop,
          region: widget.region,
          tl: agent?.tl ?? '-',
          date: now.toIso8601String().split('T')[0],
          leftAt:
              '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
          returnedAt: null,
          durationMins: null,
          maxDistanceM: res.distanceMeters >= 0 ? res.distanceMeters : 0,
          escalated: false,
          escalateReason: res.message,
          isActive: true,
        ),
      );
      setState(() {
        geoStage = GeoStage.fail;
        geoDistance = res.distanceMeters;
        errorMsg = res.message ?? 'Location check failed.';
      });
    }
  }

  Future<void> _runFingerprint() async {
    setState(() {
      errorMsg = '';
    });
    final ok = await _biometric.authenticate(
      reason: 'Confirm daily check-in for ${widget.agentName}',
    );
    if (ok) {
      final now = DateTime.now();
      checkinTimeText =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      late = now.hour > 8 || (now.hour == 8 && now.minute > 15);
      final trackingMessage = await _completeCheckIn(checkinTimeText);
      if (!mounted) return;
      setState(() {
        fingerprintOk = true;
        step = 'done';
      });
      if (trackingMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(trackingMessage)));
      }
    } else {
      setState(() {
        errorMsg = 'Fingerprint not verified.';
      });
    }
  }

  Future<String?> _completeCheckIn(String checkinTime) async {
    final a = await _agents.getAgentById(widget.agentId);
    if (a == null) return null;
    await AttendanceRepositoryImpl().recordCheckIn(
      a.id,
      checkinTime: checkinTime,
    );
    await AuditRepositoryImpl().add('${a.name} checked in — ${a.shop}', a.name);
    await _presence.upsertPresence(
      agentId: a.id,
      agentName: a.name,
      shop: a.shop,
      region: a.region,
      isActive: true,
      status: 'checked-in',
    );
    AppSession.checkedIn = true;
    return LiveMonitorService.start(
      shopName: widget.shop,
      agentId: a.id,
      scName: a.name,
      shop: a.shop,
      region: a.region,
      tl: a.tl,
    );
  }

  void _continueToSelfie() {
    setState(() {
      step = 'selfie';
    });
  }

  void _captureSelfie() {
    setState(() {
      selfieOk = true;
    });
  }

  void _retakeSelfie() {
    setState(() {
      selfieOk = false;
    });
  }

  void _proceedToFingerprint() {
    setState(() {
      step = 'fingerprint';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Check-In'),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Dashboard',
            onPressed: () {
              // For Stock Controller, "home" should return to SC home (not the generic dashboard list).
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/sc-home',
                (route) => false,
                arguments: {
                  'name': widget.agentName,
                  'shop': widget.shop,
                  'region': widget.region,
                  'agentId': widget.agentId,
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: 'Leave',
            onPressed: () => Navigator.pushNamed(
              context,
              '/leave',
              arguments: {'name': widget.agentName, 'agentId': widget.agentId},
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(
              context,
              '/agent',
              arguments: {'name': widget.agentName},
            ),
          ),
          IconButton(
            icon: const Icon(Icons.warning),
            tooltip: 'Exceptions',
            onPressed: () => Navigator.pushNamed(context, '/exceptions'),
          ),
        ],
      ),
      body: Center(
        child: AppModal(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Daily Check-In',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Confirm your location, verify identity, and record today’s attendance.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textSub,
                ),
              ),
              const SizedBox(height: 16),
              CheckInHeader(
                agentName: widget.agentName,
                shop: widget.shop,
                region: widget.region,
              ),
              const SizedBox(height: 24),
              CheckInSteps(
                step: step,
                shop: widget.shop,
                geoStage: geoStage.name,
                geoDistance: geoDistance,
                selfieOk: selfieOk,
                fingerprintOk: fingerprintOk,
                errorMsg: errorMsg,
                checkinTimeText: checkinTimeText,
                late: late,
                onGeoRetry: _runGeoCheck,
                onGeoContinue: _continueToSelfie,
                onCaptureSelfie: _captureSelfie,
                onRetakeSelfie: _retakeSelfie,
                onProceedToFingerprint: _proceedToFingerprint,
                onFingerprintScan: _runFingerprint,
              ),
              if (step == 'done')
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.text,
                  ),
                  child: const Text('Done'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
