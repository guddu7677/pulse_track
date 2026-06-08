import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Obx(() => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.track_changes, color: Color(0xFF6C63FF), size: 64),
            const SizedBox(height: 16),
            const Text('PulseTrack', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Authenticate to continue', style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 48),

            // PIN dots
            _PinDotsWidget(pin: controller.enteredPin.value),
            const SizedBox(height: 16),

            // Error message
            if (controller.authError.value != AuthError.none)
              _ErrorBanner(error: controller.authError.value),

            const SizedBox(height: 32),

            // Custom PIN pad — no external packages, CustomPainter used for circles
            _CustomPinPad(
              onDigit: controller.onPinDigitEntered,
              onDelete: controller.onPinDeleted,
              onBiometric: controller.authenticateWithBiometric,
            ),
          ],
        )),
      ),
    );
  }
}

// PIN dots drawn via CustomPainter — no external packages
class _PinDotsWidget extends StatelessWidget {
  final String pin;
  const _PinDotsWidget({required this.pin});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(160, 24),
      painter: _PinDotsPainter(filledCount: pin.length),
    );
  }
}

class _PinDotsPainter extends CustomPainter {
  final int filledCount;
  _PinDotsPainter({required this.filledCount});

  @override
  void paint(Canvas canvas, Size size) {
    const dotRadius = 10.0;
    const spacing = 36.0;
    final startX = (size.width - (3 * spacing)) / 2;

    for (int i = 0; i < 4; i++) {
      final cx = startX + i * spacing;
      final cy = size.height / 2;

      final filled = i < filledCount;
      final paint = Paint()
        ..color = filled ? const Color(0xFF6C63FF) : Colors.white24
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawCircle(Offset(cx, cy), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(_PinDotsPainter old) => old.filledCount != filledCount;
}

class _ErrorBanner extends StatelessWidget {
  final AuthError error;
  const _ErrorBanner({required this.error});

  String get _message {
    switch (error) {
      case AuthError.biometricNotAvailable: return 'Biometric not available on this device';
      case AuthError.biometricFailed: return 'Biometric failed. Use PIN instead.';
      case AuthError.pinIncorrect: return 'Incorrect PIN. Try again.';
      case AuthError.tooManyAttempts: return 'Too many attempts. Please wait.';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(_message, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
    );
  }
}

// Custom PIN pad — no external packages
class _CustomPinPad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;
  final VoidCallback onBiometric;

  const _CustomPinPad({
    required this.onDigit,
    required this.onDelete,
    required this.onBiometric,
  });

  @override
  Widget build(BuildContext context) {
    final digits = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        ...digits.map((row) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((d) => _PinButton(label: d, onTap: () => onDigit(d))).toList(),
        )),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PinButton(
              label: '',
              child: const Icon(Icons.fingerprint, color: Color(0xFF6C63FF), size: 28),
              onTap: onBiometric,
            ),
            _PinButton(label: '0', onTap: () => onDigit('0')),
            _PinButton(
              label: '',
              child: const Icon(Icons.backspace_outlined, color: Colors.white54, size: 24),
              onTap: onDelete,
            ),
          ],
        ),
      ],
    );
  }
}

class _PinButton extends StatelessWidget {
  final String label;
  final Widget? child;
  final VoidCallback onTap;

  const _PinButton({required this.label, required this.onTap, this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 80,
        height: 80,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.07),
        ),
        child: Center(
          child: child ?? Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w400),
          ),
        ),
      ),
    );
  }
}