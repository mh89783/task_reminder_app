class Task {
  final int? id; // 数据库主键，可为空
  final String title;
  final String? description;
  final DateTime dueTime; // 任务到期时间
  final bool isCompleted;
  final DateTime createdAt;

  Task({
    this.id,
    required this.title,
    this.description,
    required this.dueTime,
    this.isCompleted = false,
    required this.createdAt,
  });

  // 将 Task 对象转换为 Map，方便存入数据库
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueTime': dueTime.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0, // SQLite 用 0/1 表示布尔值
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // 从 Map 创建 Task 对象
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dueTime: DateTime.parse(map['dueTime']),
      isCompleted: map['isCompleted'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}