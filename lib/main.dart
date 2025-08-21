import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/task.dart';
import 'models/task_provider.dart';
import 'services/storage_service.dart';
import 'widgets/task_painter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.getInstance();
  runApp(MainApp(storage: storage));
}

class MainApp extends StatelessWidget {
  final StorageService storage;
  const MainApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(storage)..load(),
      child: MaterialApp(
        title: 'PocketTasks',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.system,
        home: const TaskHome(),
      ),
    );
  }
}

class TaskHome extends StatefulWidget {
  const TaskHome({super.key});

  @override
  State<TaskHome> createState() => _TaskHomeState();
}

class _TaskHomeState extends State<TaskHome> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _addController = TextEditingController();
  Timer? _debounce;
  String? _addError;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<TaskProvider>().setQuery(_searchController.text);
    });
  }

  void _addTaskInline() {
    final title = _addController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _addError = 'Title cannot be empty';
      });
      return;
    }
    context.read<TaskProvider>().addTask(title);
    setState(() {
      _addController.clear();
      _addError = null;
    });
  }

  void _toggleDone(Task task) {
    context.read<TaskProvider>().toggleDone(task);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(task.done
            ? 'Marked "${task.title}" as active'
            : 'Marked "${task.title}" as done'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            context.read<TaskProvider>().toggleDone(task);
          },
        ),
      ),
    );
  }

  void _removeTask(Task task) {
    context.read<TaskProvider>().removeTask(task);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${task.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            context.read<TaskProvider>().addTask(task.title);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _addController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;
    final doneCount = tasks.where((t) => t.done).length;
    final totalCount = tasks.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3A1C71), Color(0xFFD76D77), Color(0xFFFFAF7B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 0, top: 16, right: 8, bottom: 16),
                      child: CustomPaint(
                        size: const Size(48, 48),
                        painter: ProgressRingPainter(doneCount, totalCount),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: Text(
                              '$doneCount/$totalCount',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'PocketTasks',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _addController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Add Task',
                          hintStyle: const TextStyle(color: Colors.white54),
                          errorText: _addError,
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.08),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onChanged: (v) {
                          setState(() {
                            _addError = null;
                          });
                        },
                        onSubmitted: (_) => _addTaskInline(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.15),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
                      onPressed: _addTaskInline,
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: provider.filter == TaskFilter.all,
                      onSelected: (_) {
                        provider.setFilter(TaskFilter.all);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Active'),
                      selected: provider.filter == TaskFilter.active,
                      onSelected: (_) {
                        provider.setFilter(TaskFilter.active);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Done'),
                      selected: provider.filter == TaskFilter.done,
                      onSelected: (_) {
                        provider.setFilter(TaskFilter.done);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: tasks.isEmpty
                      ? const Center(
                          child: Text('No tasks',
                              style: TextStyle(color: Colors.white70, fontSize: 18)),
                        )
                      : ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (context, i) {
                            final task = tasks[i];
                            return Dismissible(
                              key: ValueKey(task.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              onDismissed: (_) => _removeTask(task),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _toggleDone(task),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      CustomPaint(
                                        size: const Size(28, 28),
                                        painter: TaskPainter(done: task.done),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        task.title,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          decoration: task.done
                                              ? TextDecoration.lineThrough
                                              : null,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// CustomPainter for circular progress ring
class ProgressRingPainter extends CustomPainter {
  final int done;
  final int total;
  ProgressRingPainter(this.done, this.total);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    final fgPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 5;
    canvas.drawCircle(center, radius, bgPaint);

    if (total > 0 && done > 0) {
      final sweep = (done / total) * 6.2831853; // 2*pi radians
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.5708, // start at top
        sweep,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProgressRingPainter oldDelegate) {
    return oldDelegate.done != done || oldDelegate.total != total;
  }
}
