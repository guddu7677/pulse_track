import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 1)
class Habit extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  String category;

  @HiveField(4)
  double progress;

  @HiveField(5)
  DateTime dueDate;

  @HiveField(6)
  bool isOverdue;

  Habit({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.category,
    this.progress = 0.0,
    required this.dueDate,
    this.isOverdue = false,
  });

  Habit copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    String? category,
    double? progress,
    DateTime? dueDate,
    bool? isOverdue,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      progress: progress ?? this.progress,
      dueDate: dueDate ?? this.dueDate,
      isOverdue: isOverdue ?? this.isOverdue,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'isCompleted': isCompleted,
    'category': category,
    'progress': progress,
    'dueDate': dueDate.toIso8601String(),
    'isOverdue': isOverdue,
  };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
    id: map['id'] ?? '',
    title: map['title'] ?? '',
    isCompleted: map['isCompleted'] ?? false,
    category: map['category'] ?? 'general',
    progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
    dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : DateTime.now(),
    isOverdue: map['isOverdue'] ?? false,
  );
}
