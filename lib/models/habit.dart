// lib/models/habit.dart

class Habit {
  final int? id;               // 数据库主键，可为空
  final String title;          // 习惯名称
  final String? description;   // 描述（可选）
  final String frequency;      // 频率：'daily', 'weekly', 'monthly'
  final int targetCount;       // 每日/每周/每月目标次数（比如每天喝8杯水，targetCount=8）
  final int currentCount;      // 当前已完成的次数（当天/本周/本月）
  final bool isCompleted;      // 今天/本周/本月是否已完成目标
  final DateTime createdAt;    // 创建时间
  final bool isActive;         // 是否启用（可以暂停习惯）

  Habit({
    this.id,
    required this.title,
    this.description,
    required this.frequency,
    this.targetCount = 1,
    this.currentCount = 0,
    this.isCompleted = false,
    required this.createdAt,
    this.isActive = true,
  });

  // 将 Habit 对象转换为 Map（用于存入 SQLite）
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'frequency': frequency,
      'targetCount': targetCount,
      'currentCount': currentCount,
      'isCompleted': isCompleted ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  // 从 Map 创建 Habit 对象（从数据库读取时使用）
  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      frequency: map['frequency'],
      targetCount: map['targetCount'],
      currentCount: map['currentCount'],
      isCompleted: map['isCompleted'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      isActive: map['isActive'] == 1,
    );
  }

  // 方便创建副本（用于更新时）
  Habit copyWith({
    int? id,
    String? title,
    String? description,
    String? frequency,
    int? targetCount,
    int? currentCount,
    bool? isCompleted,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}