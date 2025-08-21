import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assign/models/task.dart';
import 'package:flutter_assign/models/task_provider.dart';
import 'package:flutter_assign/services/storage_service.dart'; // Import the StorageService interface

// --- DummyStorageService Implementation ---
// This class mocks the StorageService, allowing you to test TaskProvider
// without needing actual file system operations.
class DummyStorageService implements StorageService {
  List<Task> _tasks = []; // In-memory storage for testing

  @override
  Future<List<Task>> loadTasks() async {
    return _tasks; // Return the current in-memory tasks
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    _tasks = List.from(tasks); // Simulate saving by deep copying the list
  }
}
// --- End of DummyStorageService Implementation ---

void main() {
  // Create an instance of the DummyStorageService
  final dummyStorage = DummyStorageService();

  // Initialize TaskProvider with the dummy storage
  final provider = TaskProvider(dummyStorage);

  // Group tests for better organization and reporting
  group('TaskProvider Tests', () {
    // Setup before each test
    setUp(() {
      // Reset tasks to a known state before each test
      provider.setTasks([
        Task.create('Buy groceries'),
        Task.create('Walk the dog'),
        Task.create('Call Alice'),
      ]);
      // Mark 'Buy groceries' as done for specific test cases
      final updatedTasks = [
        provider.allTasks[0].copyWith(done: true), // Use allTasks to get the raw list
        provider.allTasks[1],
        provider.allTasks[2],
      ];
      provider.setTasks(updatedTasks); // Update the provider's internal tasks

      // Reset filter and query for each test to ensure isolation
      provider.setFilter(TaskFilter.all);
      provider.setQuery('');
    });

    test('All filter returns all tasks', () {
      provider.setFilter(TaskFilter.all);
      expect(provider.tasks.length, 3);
      expect(provider.tasks.any((t) => t.title == 'Buy groceries' && t.done), isTrue);
      expect(provider.tasks.any((t) => t.title == 'Walk the dog' && !t.done), isTrue);
      expect(provider.tasks.any((t) => t.title == 'Call Alice' && !t.done), isTrue);
    });

    test('Active filter returns only active tasks', () {
      provider.setFilter(TaskFilter.active);
      expect(provider.tasks.length, 2);
      expect(provider.tasks.any((t) => t.done), isFalse); // No done tasks should be present
      expect(provider.tasks.any((t) => t.title == 'Walk the dog'), isTrue);
      expect(provider.tasks.any((t) => t.title == 'Call Alice'), isTrue);
    });

    test('Done filter returns only done tasks', () {
      provider.setFilter(TaskFilter.done);
      expect(provider.tasks.length, 1);
      expect(provider.tasks.first.title, 'Buy groceries');
      expect(provider.tasks.first.done, isTrue);
    });

    test('Text query filters tasks by title', () {
      provider.setFilter(TaskFilter.all); // Ensure no filter interferes
      provider.setQuery('dog');
      expect(provider.tasks.length, 1);
      expect(provider.tasks.first.title, 'Walk the dog');
    });

    test('Combined filter and query', () {
      provider.setFilter(TaskFilter.done); // Filter for done tasks
      provider.setQuery('buy'); // Then query for 'buy' within done tasks
      expect(provider.tasks.length, 1);
      expect(provider.tasks.first.title, 'Buy groceries');
      expect(provider.tasks.first.done, isTrue);
    });

    test('Adding a task', () async {
      await provider.addTask('New Task'); // Use async/await as addTask is async
      expect(provider.allTasks.length, 4); // Check allTasks to see total count
      expect(provider.tasks.first.title, 'New Task'); // Default filter is 'all', so it should be first
    });

    test('Toggling a task done status', () async {
      final taskToToggle = provider.allTasks[1]; // 'Walk the dog'
      expect(taskToToggle.done, isFalse);

      await provider.toggleDone(taskToToggle);
      expect(provider.allTasks[1].done, isTrue); // Check that its status changed

      await provider.toggleDone(taskToToggle); // Toggle back
      expect(provider.allTasks[1].done, isFalse);
    });

    test('Removing a task', () async {
      final taskToRemove = provider.allTasks[0]; // 'Buy groceries'
      expect(provider.allTasks.length, 3);

      await provider.removeTask(taskToRemove);
      expect(provider.allTasks.length, 2);
      expect(provider.allTasks.contains(taskToRemove), isFalse);
    });
  });
}