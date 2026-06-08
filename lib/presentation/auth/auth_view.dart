import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Obx(() => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Icon(Icons.track_changes, color: Theme.of(context).colorScheme.primary, size: 64),
            const SizedBox(height: 16),
            Text('PulseTrack', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Authenticate to continue', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 14)),
            const SizedBox(height: 48),
            _PinDotsWidget(pin: controller.enteredPin.value),
            const SizedBox(height: 16),
            if (controller.authError.value != AuthError.none)
              _ErrorBanner(error: controller.authError.value),

            const SizedBox(height: 32),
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

class _PinDotsWidget extends StatelessWidget {
  final String pin;
  const _PinDotsWidget({required this.pin});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final filled = index < pin.length;
        final theme = Theme.of(context);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          width: filled ? 18 : 12,
          height: filled ? 18 : 12,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled
                ? const Color(0xFF6C63FF)
                : (theme.brightness == Brightness.dark
                    ? Colors.white24
                    : theme.colorScheme.onSurface.withOpacity(0.15)),
            boxShadow: filled ? [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 1,
              )
            ] : null,
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _PinDotPainter(filled: filled),
          ),
        );
      }),
    );
  }
}

class _PinDotPainter extends CustomPainter {
  final bool filled;
  _PinDotPainter({required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    if (filled) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 4, paint);
    }
  }

  @override
  bool shouldRepaint(_PinDotPainter old) => old.filled != filled;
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
              child: Icon(Icons.fingerprint, color: Theme.of(context).colorScheme.primary, size: 28),
              onTap: onBiometric,
            ),
            _PinButton(label: '0', onTap: () => onDigit('0')),
            _PinButton(
              label: '',
              child: Icon(Icons.backspace_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), size: 24),
              onTap: onDelete,
            ),
          ],
        ),
      ],
    );
  }
}

class _PinButton extends StatefulWidget {
  final String label;
  final Widget? child;
  final VoidCallback onTap;

  const _PinButton({required this.label, required this.onTap, this.child});

  @override
  State<_PinButton> createState() => _PinButtonState();
}

class _PinButtonState extends State<_PinButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 80,
        height: 80,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isPressed 
              ? theme.colorScheme.primary.withOpacity(0.4) 
              : (isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.05)),
          border: Border.all(
            color: _isPressed ? theme.colorScheme.primary : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: _isPressed ? [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
            )
          ] : null,
        ),
        child: Center(
          child: widget.child ?? Text(
            widget.label,
            style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.w400),
          ),
        ),
      ),
    );
  }
}