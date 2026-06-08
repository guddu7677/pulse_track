import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:get/get.dart';
import 'package:pulse_tracker/core/services/haptic_service.dart';
import 'package:pulse_tracker/data/models/task.dart';
import 'task_controller.dart';

class TaskBoardView extends StatelessWidget {
  const TaskBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TaskController>();
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Tasks', style: TextStyle(color: theme.colorScheme.onSurface)),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: theme.colorScheme.primary),
            onPressed: () => _showAddTask(context, controller),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _SkeletonLoader();
        }
        if (controller.tasks.isEmpty) {
          return Center(
            child: Text('No tasks yet. Tap + to add.', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.38))),
          );
        }
        return ReorderableListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.tasks.length,
          onReorder: controller.reorderTasks,
          onReorderStart: (index) {
            Get.find<HapticService>().lightImpact();
          },
          onReorderEnd: (index) {
            Get.find<HapticService>().successImpact();
          },
          proxyDecorator: (child, index, animation) => Material(
            color: Colors.transparent,
            child: child,
          ),
          itemBuilder: (context, index) {
            final task = controller.tasks[index];
            return _SwipeTaskCard(
              key: ValueKey(task.id),
              task: task,
              onComplete: () => controller.completeTask(task.id),
              onDelete: () => controller.deleteTask(task.id),
            );
          },
        );
      }),
    );
  }

  void _showAddTask(BuildContext context, TaskController controller) {
    final textController = TextEditingController();
    final theme = Theme.of(context);
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: theme.colorScheme.onSurface.withOpacity(0.15), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            TextField(
              controller: textController,
              autofocus: true,
              style: TextStyle(color: theme.colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Task title...',
                hintStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.38)),
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
              onPressed: () {
                if (textController.text.isNotEmpty) {
                  controller.addTask(textController.text);
                  Get.back();
                }
              },
              child:  Text('Add Task',style: TextStyle(color: Colors.white),),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCheckmark extends StatefulWidget {
  final bool isCompleted;
  final double progress;
  final VoidCallback onTap;

  const _AnimatedCheckmark({
    required this.isCompleted,
    required this.progress,
    required this.onTap,
  });

  @override
  State<_AnimatedCheckmark> createState() => _AnimatedCheckmarkState();
}

class _AnimatedCheckmarkState extends State<_AnimatedCheckmark> with SingleTickerProviderStateMixin {
  late AnimationController _checkController;
  late Animation<double> _checkAnimation;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _checkAnimation = CurvedAnimation(
      parent: _checkController,
      curve: Curves.elasticOut,
    );

    if (widget.isCompleted) {
      _checkController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_AnimatedCheckmark oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCompleted != oldWidget.isCompleted) {
      if (widget.isCompleted) {
        _checkController.forward();
      } else {
        _checkController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uncompletedColor = theme.brightness == Brightness.dark
        ? Colors.white24
        : theme.colorScheme.onSurface.withOpacity(0.2);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _checkAnimation,
        builder: (context, _) {
          return CustomPaint(
            size: const Size(28, 28),
            painter: _CheckmarkPainter(
              isCompleted: widget.isCompleted,
              progress: widget.isCompleted ? _checkAnimation.value : widget.progress,
              uncompletedColor: uncompletedColor,
            ),
          );
        },
      ),
    );
  }
}

class _SwipeTaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const _SwipeTaskCard({
    super.key,
    required this.task,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  State<_SwipeTaskCard> createState() => _SwipeTaskCardState();
}

class _SwipeTaskCardState extends State<_SwipeTaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  double _dragOffset = 0;
  static const _completeThreshold = 100.0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController.unbounded(vsync: this);
    
    _animController.addListener(() {
      if (mounted) {
        setState(() {
          _dragOffset = _animController.value;
        });
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onHorizontalEnd(DragEndDetails details) {
    if (_dragOffset > _completeThreshold) {
      widget.onComplete();
    }
    _springBack();
  }

  void _springBack() {
    const spring = SpringDescription(mass: 1, stiffness: 500, damping: 30);
    final simulation = SpringSimulation(spring, _dragOffset, 0, 0);
    _animController.animateWith(simulation).whenComplete(() {
      if (mounted) setState(() => _dragOffset = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final swipeProgress = (_dragOffset / _completeThreshold).clamp(0.0, 1.0);

    final startColor = theme.cardColor;
    final endColor = isDark ? const Color(0xFF1A3A2E) : const Color(0xFFE8F5E9);
    final cardColor = Color.lerp(startColor, endColor, swipeProgress);

    return GestureDetector(
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalEnd,
      child: Transform.translate(
        offset: Offset(_dragOffset, 0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.07)),
            boxShadow: isDark ? null : [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            children: [
              _AnimatedCheckmark(
                isCompleted: widget.task.isCompleted,
                progress: widget.task.isCompleted ? 1.0 : swipeProgress,
                onTap: widget.onComplete,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.task.title,
                      style: TextStyle(
                        color: widget.task.isCompleted 
                            ? theme.colorScheme.onSurface.withOpacity(0.38) 
                            : theme.colorScheme.onSurface,
                        decoration: widget.task.isCompleted ? TextDecoration.lineThrough : null,
                        fontSize: 15,
                      ),
                    ),
                    if (swipeProgress > 0.1) ...[
                      const SizedBox(height: 4),
                      Text('✓ Done', style: TextStyle(color: const Color(0xFF4CAF50).withOpacity(swipeProgress), fontSize: 12, fontWeight: FontWeight.bold)),
                    ]
                  ],
                ),
              ),
              Icon(Icons.drag_handle, color: theme.colorScheme.onSurface.withOpacity(0.24), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (_dragOffset + details.delta.dx < 0) return;
    setState(() => _dragOffset += details.delta.dx);
  }
}

class _CheckmarkPainter extends CustomPainter {
  final bool isCompleted;
  final double progress;
  final Color uncompletedColor;

  _CheckmarkPainter({
    required this.isCompleted,
    required this.progress,
    required this.uncompletedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final circlePaint = Paint()
      ..color = isCompleted
          ? const Color(0xFF6C63FF)
          : Color.lerp(uncompletedColor, const Color(0xFF6C63FF), progress)!
      ..style = isCompleted ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      circlePaint,
    );

    if (isCompleted || progress > 0.5) {
      final checkPaint = Paint()
        ..color = isCompleted ? Colors.white : Colors.white.withOpacity((progress - 0.5) * 2)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final path = Path()
        ..moveTo(size.width * 0.25, size.height * 0.5)
        ..lineTo(size.width * 0.45, size.height * 0.7)
        ..lineTo(size.width * 0.75, size.height * 0.3);

      canvas.drawPath(path, checkPaint);
    }
  }

  @override
  bool shouldRepaint(_CheckmarkPainter old) =>
      old.isCompleted != isCompleted || 
      old.progress != progress ||
      old.uncompletedColor != uncompletedColor;
}

class _SkeletonLoader extends StatefulWidget {
  @override
  State<_SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<_SkeletonLoader> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _shimmerAnimation = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, _) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: List.generate(5, (i) => _SkeletonCard(shimmerValue: _shimmerAnimation.value)),
          ),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double shimmerValue;
  const _SkeletonCard({required this.shimmerValue});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final baseColor = theme.cardColor;
    final highlightColor = isDark ? const Color(0xFF2A2A3E) : const Color(0xFFE5E5F0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment(shimmerValue - 1, 0),
          end: Alignment(shimmerValue, 0),
          colors: [baseColor, highlightColor, baseColor],
        ),
      ),
    );
  }
}