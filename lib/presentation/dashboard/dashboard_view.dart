import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dashboard_controller.dart';
import '../../core/routes/app_routes.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('PulseTrack', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.task_alt, color: Color(0xFF6C63FF)),
            onPressed: () => Get.toNamed(AppRoutes.tasks),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Today\'s Progress', style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 24),

            // Concentric activity rings — CustomPainter, no SVG/chart packages
            Center(
              child: Obx(() => GestureDetector(
                onTapUp: (details) => _handleRingTap(details, controller, context),
                child: CustomPaint(
                  size: const Size(280, 280),
                  painter: _ActivityRingsPainter(
                    rings: controller.rings,
                    animationValue: controller.ringAnimation.value,
                  ),
                ),
              )),
            ),
            const SizedBox(height: 32),

            // Ring legend
            Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: controller.rings.map((ring) => Column(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: Color(ring.color))),
                  const SizedBox(height: 4),
                  Text(ring.label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                  Text('${(ring.progress * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              )).toList(),
            )),
            const SizedBox(height: 40),

            // Pomodoro timer
            const Text('Focus Timer', style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 16),
            Center(child: _PomodoroWidget()),
          ],
        ),
      ),
    );
  }

  void _handleRingTap(TapUpDetails details, DashboardController controller, BuildContext context) {
    // Determine which ring was tapped based on distance from center
    final center = const Offset(140, 140);
    final tap = details.localPosition;
    final distance = (tap - center).distance;

    HabitRing? tappedRing;
    if (distance < 60) tappedRing = controller.rings[2]; // inner
    else if (distance < 95) tappedRing = controller.rings[1]; // middle
    else if (distance < 130) tappedRing = controller.rings[0]; // outer

    if (tappedRing != null) _showHabitDetail(context, tappedRing);
  }

  void _showHabitDetail(BuildContext context, HabitRing ring) {
    // Custom bottom sheet — NOT showModalBottomSheet defaults
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
      pageBuilder: (_, __, ___) => Align(
        alignment: Alignment.bottomCenter,
        child: _HabitDetailSheet(ring: ring),
      ),
    );
  }
}

// Custom bottom sheet with custom drag handle
class _HabitDetailSheet extends StatelessWidget {
  final HabitRing ring;
  const _HabitDetailSheet({required this.ring});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Custom drag handle
            CustomPaint(
              size: const Size(60, 20),
              painter: _DragHandlePainter(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, color: Color(ring.color))),
                const SizedBox(width: 12),
                Text(ring.label, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: ring.progress,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(Color(ring.color)),
              borderRadius: BorderRadius.circular(4),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text('${(ring.progress * 100).round()}% complete today', style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _DragHandlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.25, size.height / 2), Offset(size.width * 0.75, size.height / 2), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// Activity rings CustomPainter — no SVG, no chart packages
class _ActivityRingsPainter extends CustomPainter {
  final List<HabitRing> rings;
  final double animationValue;

  _ActivityRingsPainter({required this.rings, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radii = [size.width * 0.46, size.width * 0.34, size.width * 0.22];
    const strokeWidth = 20.0;

    for (int i = 0; i < rings.length; i++) {
      final radius = radii[i];
      final ring = rings[i];

      // Background track
      final trackPaint = Paint()
        ..color = Color(ring.color).withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawCircle(center, radius, trackPaint);

      // Progress arc — animated via animationValue
      final progressPaint = Paint()
        ..color = Color(ring.color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * pi * ring.progress * animationValue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2, // start from top
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ActivityRingsPainter old) =>
      old.animationValue != animationValue || old.rings != rings;
}

// Pomodoro widget with circular countdown arc
class _PomodoroWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    return Obx(() => Column(
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: CustomPaint(
            painter: _PomodoroPainter(progress: controller.pomodoroProgress),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(controller.pomodoroTimeDisplay, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()])),
                  const Text('FOCUS', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 2)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (controller.pomodoroState.value == PomodoroState.idle || controller.pomodoroState.value == PomodoroState.paused)
              _PomodoroButton(label: 'Start', color: const Color(0xFF6C63FF), onTap: controller.startPomodoro),
            if (controller.pomodoroState.value == PomodoroState.running)
              _PomodoroButton(label: 'Pause', color: Colors.orange, onTap: controller.pausePomodoro),
            const SizedBox(width: 12),
            _PomodoroButton(label: 'Reset', color: Colors.white24, onTap: controller.resetPomodoro),
          ],
        ),
      ],
    ));
  }
}

class _PomodoroButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _PomodoroButton({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _PomodoroPainter extends CustomPainter {
  final double progress;
  _PomodoroPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Background track
    canvas.drawCircle(center, radius, Paint()
      ..color = Colors.white.withOpacity(0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8);

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = const Color(0xFF6C63FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PomodoroPainter old) => old.progress != progress;
}