import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:get/get.dart';
import 'task_controller.dart';
import '../../data/models/task.dart';
import '../../core/services/haptic_service.dart';

class TaskBoardView extends StatelessWidget {
  const TaskBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TaskController>();
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Tasks', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF6C63FF)),
            onPressed: () => _showAddTask(context, controller),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _SkeletonLoader();
        }
        if (controller.tasks.isEmpty) {
          return const Center(
            child: Text('No tasks yet. Tap + to add.', style: TextStyle(color: Colors.white38)),
          );
        }
        return ReorderableListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.tasks.length,
          onReorder: controller.reorderTasks,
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
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            TextField(
              controller: textController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Task title...',
                hintStyle: TextStyle(color: Colors.white38),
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
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }
}

// Spring swipe card — Dismissible is FORBIDDEN per task spec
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
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onHorizontalUpdate(DragUpdateDetails details) {
    setState(() => _dragOffset += details.delta.dx);
  }

  void _onHorizontalEnd(DragEndDetails details) {
    if (_dragOffset > _completeThreshold) {
      widget.onComplete();
    }
    // Spring back to origin regardless
    _springBack();
  }

  void _springBack() {
    // SpringSimulation — Dismissible widget is forbidden, using physics directly
    const spring = SpringDescription(mass: 1, stiffness: 500, damping: 30);
    final simulation = SpringSimulation(spring, _dragOffset, 0, 0);
    _animController.animateWith(simulation).whenComplete(() {
      if (mounted) setState(() => _dragOffset = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final swipeProgress = (_dragOffset / _completeThreshold).clamp(0.0, 1.0);

    return GestureDetector(
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalEnd,
      child: Transform.translate(
        offset: Offset(_dragOffset, 0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Color.lerp(const Color(0xFF1A1A2E), const Color(0xFF1A3A2E), swipeProgress),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Row(
            children: [
              // Custom checkmark via CustomPainter — no Icon widget
              CustomPaint(
                size: const Size(28, 28),
                painter: _CheckmarkPainter(
                  isCompleted: widget.task.isCompleted,
                  progress: widget.task.isCompleted ? 1.0 : swipeProgress,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.task.title,
                  style: TextStyle(
                    color: widget.task.isCompleted ? Colors.white38 : Colors.white,
                    decoration: widget.task.isCompleted ? TextDecoration.lineThrough : null,
                    fontSize: 15,
                  ),
                ),
              ),
              if (swipeProgress > 0.1)
                Opacity(
                  opacity: swipeProgress,
                  child: const Text('✓ Done', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 12)),
                ),
              // Drag handle for reorder
              const Icon(Icons.drag_handle, color: Colors.white24, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    // Only allow right swipe
    if (_dragOffset + details.delta.dx < 0) return;
    setState(() => _dragOffset += details.delta.dx);
  }
}

// Custom checkmark drawn via CustomPainter — no external packages
class _CheckmarkPainter extends CustomPainter {
  final bool isCompleted;
  final double progress;

  _CheckmarkPainter({required this.isCompleted, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final circlePaint = Paint()
      ..color = isCompleted
          ? const Color(0xFF6C63FF)
          : Color.lerp(Colors.white24, const Color(0xFF6C63FF), progress)!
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
      old.isCompleted != isCompleted || old.progress != progress;
}

// Skeleton loading screen while Hive data loads on cold start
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment(shimmerValue - 1, 0),
          end: Alignment(shimmerValue, 0),
          colors: const [Color(0xFF1A1A2E), Color(0xFF2A2A3E), Color(0xFF1A1A2E)],
        ),
      ),
    );
  }
}