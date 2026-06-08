import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pulse_tracker/presentation/dashboard/dashboard_view.dart';
import '../../core/services/haptic_service.dart';

class HabitRing {
  final String label;
  final double progress; 
  final int color;

  const HabitRing({required this.label, required this.progress, required this.color});
}

enum PomodoroState { idle, running, paused, completed }

class DashboardController extends GetxController with GetTickerProviderStateMixin {
  final _haptic = Get.find<HapticService>();
  final rings = <HabitRing>[
    const HabitRing(label: 'Exercise', progress: 0.75, color: 0xFFFF6B6B),
    const HabitRing(label: 'Mindfulness', progress: 0.5, color: 0xFF6C63FF),
    const HabitRing(label: 'Learning', progress: 0.9, color: 0xFF4ECDC4),
  ].obs;

  late AnimationController _animationController;
  late Animation<double> _curvedAnimation;
  final ringAnimation = 0.0.obs; 

  final pomodoroState = PomodoroState.idle.obs;
  final pomodoroSecondsLeft = (25 * 60).obs;
  static const _totalSeconds = 25 * 60;
  Timer? _pomodoroTimer;

  @override
  void onInit() {
    super.onInit();
        _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _curvedAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _curvedAnimation.addListener(() {
      ringAnimation.value = _curvedAnimation.value;
    });

    _animationController.forward();
  }

  @override
  void onReady() {
    super.onReady();
    _checkInitialDeepLinks();
  }

  @override
  void onClose() {
    _animationController.dispose();
    _pomodoroTimer?.cancel();
    super.onClose();
  }

  void _checkInitialDeepLinks() {
    final habitId = Get.parameters['id'];
    if (habitId != null) {
      final matched = rings.firstWhereOrNull(
        (r) => r.label.toLowerCase() == habitId.toLowerCase(),
      );
      if (matched != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          openHabitDetailSheet(matched);
        });
      }
    }

    final sessionId = Get.parameters['sessionId'];
    if (sessionId != null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        startPomodoro();
      });
    }
  }

  void openHabitDetailSheet(HabitRing ring) {
    Get.generalDialog(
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
        child: GetBuilder<DashboardController>(
          builder: (_) => HabitDetailSheet(ring: ring),
        ),
      ),
    );
  }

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