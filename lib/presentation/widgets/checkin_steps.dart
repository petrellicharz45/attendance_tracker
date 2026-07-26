import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'pill.dart';

typedef VoidAsyncCallback = Future<void> Function();

class CheckInSteps extends StatelessWidget {
  final String step;
  final String shop;
  final String geoStage; // checking|ok|fail
  final int? geoDistance;
  final bool selfieOk;
  final bool fingerprintOk;
  final String errorMsg;
  final String checkinTimeText;
  final bool late;

  final VoidAsyncCallback onGeoRetry;
  final VoidCallback onGeoContinue;
  final VoidCallback onCaptureSelfie;
  final VoidCallback onRetakeSelfie;
  final VoidCallback onProceedToFingerprint;
  final VoidAsyncCallback onFingerprintScan;

  const CheckInSteps({
    super.key,
    required this.step,
    required this.shop,
    required this.geoStage,
    required this.geoDistance,
    required this.selfieOk,
    required this.fingerprintOk,
    required this.errorMsg,
    required this.checkinTimeText,
    required this.late,
    required this.onGeoRetry,
    required this.onGeoContinue,
    required this.onCaptureSelfie,
    required this.onRetakeSelfie,
    required this.onProceedToFingerprint,
    required this.onFingerprintScan,
  });

  @override
  Widget build(BuildContext context) {
    if (step == 'geo') {
      return _buildGeo();
    }
    if (step == 'selfie') {
      return _buildSelfie();
    }
    if (step == 'fingerprint') {
      return _buildFingerprint();
    }
    return _buildDone();
  }

  Widget _buildGeo() {
    if (geoStage == 'checking') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 2),
          const Text(
            'Checking your location…',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          const Icon(Icons.my_location, color: AppColors.accent, size: 44),
          const SizedBox(height: 10),
          Text(
            'Verifying you are at $shop',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Text(
            'Must be within 8 metres of the service centre',
            style: TextStyle(fontSize: 11, color: AppColors.accent),
          ),
          if (errorMsg.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              errorMsg,
              style: const TextStyle(fontSize: 11, color: AppColors.red),
            ),
          ],
        ],
      );
    }

    if (geoStage == 'ok') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: AppColors.green, size: 44),
          const SizedBox(height: 12),
          const Text(
            'Location Verified',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.08),
              border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📍 $shop',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Distance: ${geoDistance ?? 0}m — within allowed radius ✓',
                  style: TextStyle(fontSize: 12, color: AppColors.textSub),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onGeoContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continue — Take Geotagged Selfie →'),
            ),
          ),
        ],
      );
    }

    // geoStage == fail
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cancel, color: AppColors.red, size: 44),
        const SizedBox(height: 12),
        const Text(
          'Too Far Away',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.red,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.red.withValues(alpha: 0.08),
            border: Border.all(color: AppColors.red.withValues(alpha: 0.25)),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '⚠ ${geoDistance ?? 0}m from $shop',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Move closer to the shop and retry.',
                style: TextStyle(fontSize: 12, color: AppColors.textSub),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onGeoRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('🔄 Retry'),
          ),
        ),
        if (errorMsg.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            errorMsg,
            style: const TextStyle(fontSize: 11, color: AppColors.red),
          ),
        ],
      ],
    );
  }

  Widget _buildSelfie() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.green.withValues(alpha: 0.08),
            border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '📍 Geotag attached: $shop',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.green,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(60),
            border: Border.all(
              color: selfieOk ? AppColors.green : AppColors.accent,
              width: 3,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            selfieOk ? Icons.check : Icons.camera_alt,
            color: selfieOk ? AppColors.green : AppColors.accent,
            size: 52,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          selfieOk
              ? '✓ Selfie captured with location tag'
              : 'Face clearly visible · No sunglasses · Good lighting',
          style: TextStyle(
            fontSize: 12,
            color: selfieOk ? AppColors.green : AppColors.textSub,
          ),
        ),
        const SizedBox(height: 14),
        if (!selfieOk)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onCaptureSelfie,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('📸 Capture Geotagged Selfie'),
            ),
          )
        else ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onProceedToFingerprint,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continue — Fingerprint →'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onRetakeSelfie,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.border),
                foregroundColor: AppColors.muted,
              ),
              child: const Text('Retake'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFingerprint() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Place finger on phone sensor',
          style: TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        const Icon(Icons.fingerprint, color: AppColors.accent, size: 76),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onFingerprintScan,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Scan Fingerprint'),
          ),
        ),
        if (errorMsg.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(errorMsg, style: TextStyle(fontSize: 11, color: AppColors.red)),
        ],
      ],
    );
  }

  Widget _buildDone() {
    final c = late ? AppColors.yellow : AppColors.green;
    final pill = late ? 'LATE CHECK-IN' : 'ON TIME';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, color: AppColors.green, size: 52),
        const SizedBox(height: 12),
        Text(
          'Checked In!',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: AppColors.green,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$checkinTimeText · $shop',
          style: TextStyle(fontSize: 12, color: AppColors.textSub),
        ),
        const SizedBox(height: 16),
        Pill(label: pill, color: c),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '✅ Location verified — ${geoDistance ?? 0}m from service centre',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 6),
              Text(
                '✅ Geotagged selfie captured',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 6),
              Text(
                '✅ Fingerprint authenticated',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
