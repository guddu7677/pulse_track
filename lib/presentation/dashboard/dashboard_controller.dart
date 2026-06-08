import 'dart:async';
import 'package:get/get.dart';
import '../../core/services/haptic_service.dart';

class HabitRing {
  final String label;
  final double progress; // 0.0 to 1.0
  final int color;

  const HabitRing({required this.label, required this.progress, required this.color});
}

enum PomodoroState { idle, running, paused, completed }

class DashboardController extends GetxController with GetTickerProviderStateMixin {
  final _haptic = Get.find<HapticService>();

  // Habit rings data
  final rings = <HabitRing>[
    const HabitRing(label: 'Exercise', progress: 0.75, color: 0xFFFF6B6B),
    const HabitRing(label: 'Mindfulness', progress: 0.5, color: 0xFF6C63FF),
    const HabitRing(label: 'Learning', progress: 0.9, color: 0xFF4ECDC4),
  ].obs;

  final ringAnimation = 0.0.obs; // 0.0 → 1.0 drives ring draw

  // Pomodoro
  final pomodoroState = PomodoroState.idle.obs;
  final pomodoroSecondsLeft = (25 * 60).obs;
  static const _totalSeconds = 25 * 60;
  Timer? _pomodoroTimer;

  @override
  void onInit() {
    super.onInit();
    _animateRings();
  }

  @override
  void onClose() {
    _pomodoroTimer?.cancel();
    super.onClose();
  }

  void _animateRings() {
    // Animate from 0 to 1 over 1.5 seconds using a periodic timer
    const duration = Duration(milliseconds: 1500);
    const steps = 60;
    const stepDuration = Duration(milliseconds: 1500 ~/ steps);
    int step = 0;

    Timer.periodic(stepDuration, (timer) {
      step++;
      ringAnimation.value = step / steps;
      if (step >= steps) {
        ringAnimation.value = 1.0;
        timer.cancel();
      }
    });
  }

  // Pomodoro controls
  void startPomodoro() {
    pomodoroState.value = PomodoroState.running;
    _haptic.lightImpact();
    _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (pomodoroSecondsLeft.value <= 0) {
        _pomodoroTimer?.cancel();
        pomodoroState.value = PomodoroState.completed;
        _haptic.successImpact();
        return;
      }
      pomodoroSecondsLeft.value--;
    });
  }

  void pausePomodoro() {
    _pomodoroTimer?.cancel();
    pomodoroState.value = PomodoroState.paused;
    _haptic.lightImpact();
  }

  void resetPomodoro() {
    _pomodoroTimer?.cancel();
    pomodoroSecondsLeft.value = _totalSeconds;
    pomodoroState.value = PomodoroState.idle;
  }

  double get pomodoroProgress => 1.0 - (pomodoroSecondsLeft.value / _totalSeconds);

  String get pomodoroTimeDisplay {
    final m = pomodoroSecondsLeft.value ~/ 60;
    final s = pomodoroSecondsLeft.value % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}