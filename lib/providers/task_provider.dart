import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';

// 定义一个 StateNotifier 来管理任务列表状态
class TaskNotifier extends StateNotifier<List<Task>> {
  TaskNotifier() : super([]);

  final DatabaseHelper _dbHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();

  // 加载所有任务
  Future<void> loadTasks() async {
    final tasks = await _dbHelper.getTasks();
    state = tasks;
  }

  // 添加新任务
  Future<void> addTask(Task task) async {
    // 1. 插入数据库
    final id = await _dbHelper.insertTask(task);
    final newTask = Task(
      id: id,
      title: task.title,
      description: task.description,
      dueTime: task.dueTime,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
    );
    // 2. 更新状态 (UI)
    state = [...state, newTask];
    // 3. 调度通知
    await _notificationService.scheduleNotification(
      id: id,
      title: '任务提醒',
      body: task.title,
      scheduledTime: task.dueTime,
    );
  }

  // 完成任务
  Future<void> completeTask(Task task) async {
    final updatedTask = Task(
      id: task.id,
      title: task.title,
      description: task.description,
      dueTime: task.dueTime,
      isCompleted: true,
      createdAt: task.createdAt,
    );
    // 1. 更新数据库
    await _dbHelper.updateTask(updatedTask);
    // 2. 更新状态
    state = state.map((t) => t.id == task.id ? updatedTask : t).toList();
    // 3. 取消通知
    if (task.id != null) {
      await _notificationService.cancelNotification(task.id!);
    }
  }

  // ... 其他操作如删除任务、稍后提醒等
}

// 创建一个 Riverpod Provider，让其他地方可以访问 TaskNotifier
final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier();
});