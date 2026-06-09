import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pulse_tracker/core/routes/app_routes.dart';
import 'package:pulse_tracker/core/theme/theme_controller.dart';
import 'dashboard_controller.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('PulseTrack', style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold)),
        actions: [
          Obx(() {
            final themeController = Get.find<ThemeController>();
            final isDark = themeController.themeMode.value == ThemeMode.system
                ? Get.isPlatformDarkMode
                : themeController.themeMode.value == ThemeMode.dark;
            return IconButton(
              icon: Icon(
                isDark ? Icons.light_mode : Icons.dark_mode,
                color: theme.colorScheme.primary,
              ),
              onPressed: () => themeController.toggleTheme(),
            );
          }),
          IconButton(
            icon: Icon(Icons.task_alt, color: theme.colorScheme.primary),
            onPressed: () => Get.toNamed(AppRoutes.tasks),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today\'s Progress', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 14)),
            const SizedBox(height: 24),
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
            Obx(() {
              final reflow = Get.find<ThemeController>().isLargeText;
              final legendItems = controller.rings.map((ring) {
                final ringWidget = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: Color(ring.color))),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ring.label, style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w500)),
                        Text('${(ring.progress * 100).round()}% completed', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
                      ],
                    ),
                  ],
                );

                if (reflow) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ringWidget,
                  );
                } else {
                  return Column(
                    children: [
                      Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: Color(ring.color))),
                      const SizedBox(height: 4),
                      Text(ring.label, style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 11)),
                      Text('${(ring.progress * 100).round()}%', style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  );
                }
              }).toList();

              if (reflow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: legendItems,
                );
              } else {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: legendItems,
                );
              }
            }),
            const SizedBox(height: 40),
            Text('Focus Timer', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 14)),
            const SizedBox(height: 16),
            Center(child: _PomodoroWidget()),
          ],
        ),
      ),
    );
  }

  void _handleRingTap(TapUpDetails details, DashboardController controller, BuildContext context) {
    final center = const Offset(140, 140);
    final tap = details.localPosition;
    final distance = (tap - center).distance;

    HabitRing? tappedRing;
    if (distance < 60) tappedRing = controller.rings[2]; 
    else if (distance < 95) tappedRing = controller.rings[1]; 
    else if (distance < 130) tappedRing = controller.rings[0]; 

    if (tappedRing != null) controller.openHabitDetailSheet(tappedRing);
  }
}

class HabitDetailSheet extends StatelessWidget {
  final HabitRing ring;
  const HabitDetailSheet({required this.ring});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: const Size(60, 20),
              painter: _DragHandlePainter(theme.colorScheme.onSurface.withOpacity(0.15)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, color: Color(ring.color))),
                const SizedBox(width: 12),
                Text(ring.label, style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: ring.progress,
              backgroundColor: theme.brightness == Brightness.dark ? Colors.white12 : Colors.black12,
              valueColor: AlwaysStoppedAnimation<Color>(Color(ring.color)),
              borderRadius: BorderRadius.circular(4),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text('${(ring.progress * 100).round()}% complete today', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _DragHandlePainter extends CustomPainter {
  final Color color;
  _DragHandlePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.25, size.height / 2), Offset(size.width * 0.75, size.height / 2), paint);
  }

  @override
  bool shouldRepaint(_DragHandlePainter old) => old.color != color;
}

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

      final trackPaint = Paint()
        ..color = Color(ring.color).withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawCircle(center, radius, trackPaint);
      final progressPaint = Paint()
        ..color = Color(ring.color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * pi * ring.progress * animationValue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2, 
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
            painter: _PomodoroPainter(
              progress: controller.pomodoroProgress,
              colorScheme: Theme.of(context).colorScheme,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(controller.pomodoroTimeDisplay, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 32, fontWeight: FontWeight.bold, fontFeatures: const [FontFeature.tabularFigures()])),
                  Text('FOCUS', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 11, letterSpacing: 2)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Obx(() {
          final theme = Theme.of(context);
          final reflow = Get.find<ThemeController>().isLargeText;
          final buttons = [
            if (controller.pomodoroState.value == PomodoroState.idle || controller.pomodoroState.value == PomodoroState.paused)
              _PomodoroButton(label: 'Start', color: theme.colorScheme.primary, onTap: controller.startPomodoro),
            if (controller.pomodoroState.value == PomodoroState.running)
              _PomodoroButton(label: 'Pause', color: Colors.orange, onTap: controller.pausePomodoro),
            if (!reflow) const SizedBox(width: 12),
            if (reflow) const SizedBox(height: 12),
            _PomodoroButton(label: 'Reset', color: theme.colorScheme.onSurface.withOpacity(0.12), onTap: controller.resetPomodoro),
          ];

          if (reflow) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: buttons,
            );
          } else {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: buttons,
            );
          }
        }),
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
    final theme = Theme.of(context);
    final isReset = label == 'Reset';
    final textColor = isReset ? theme.colorScheme.onSurface : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Text(
          label,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _PomodoroPainter extends CustomPainter {
  final double progress;
  final ColorScheme colorScheme;
  _PomodoroPainter({required this.progress, required this.colorScheme});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    canvas.drawCircle(center, radius, Paint()
      ..color = colorScheme.onSurface.withOpacity(0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = colorScheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PomodoroPainter old) =>
      old.progress != progress || old.colorScheme != colorScheme;
}