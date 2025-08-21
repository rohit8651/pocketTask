import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'task.dart';
import '../services/storage_service.dart';

enum TaskFilter { all, active, done }

class TaskProvider extends ChangeNotifier {
  final StorageService storage;
  List<Task> _tasks = [];
  String _query = '';
  TaskFilter _filter = TaskFilter.all;

  TaskProvider(this.storage);

  List<Task> get tasks => _filteredTasks();
  
  List<Task> get allTasks => _tasks; // Added a getter to get the unfiltered list

  TaskFilter get filter => _filter;

  Future<void> load() async {
    _tasks = await storage.loadTasks();
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    final task = Task.create(title);
    _tasks.insert(0, task);
    await storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> toggleDone(Task task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      _tasks[idx] = _tasks[idx].copyWith(done: !_tasks[idx].done);
      await storage.saveTasks(_tasks);
      notifyListeners();
    }
  }

  Future<void> removeTask(Task task) async {
    _tasks.removeWhere((t) => t.id == task.id);
    await storage.saveTasks(_tasks);
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  // For testing
  void setTasks(List<Task> tasks) {
    _tasks = tasks;
    notifyListeners();
  }

  List<Task> _filteredTasks() {
    var filtered = _tasks;
    if (_filter == TaskFilter.active) {
      filtered = filtered.where((t) => !t.done).toList();
    } else if (_filter == TaskFilter.done) {
      filtered = filtered.where((t) => t.done).toList();
    }
    if (_query.isNotEmpty) {
      filtered = filtered
          .where((t) => t.title.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }
    return filtered;
  }
}