import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'users_tasks.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  List<Map<String, String>> tasks = [];

  // кольори AppBar і елементів
  Color _primaryColor = Colors.deepPurple;
  Color _secondaryColor = Colors.deepPurple.shade200;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _loadColors();
  }

  Future<void> _loadTasks() async {
    final loadedTasks = await UserTasksStorage.getTasks();
    setState(() {
      tasks = loadedTasks;
    });
  }

  Future<void> _loadColors() async {
    final prefs = await SharedPreferences.getInstance();
    int primaryValue = prefs.getInt('primaryColor') ?? Colors.deepPurple.value;
    int secondaryValue =
        prefs.getInt('secondaryColor') ?? Colors.deepPurple.shade200.value;

    setState(() {
      _primaryColor = Color(primaryValue);
      _secondaryColor = Color(secondaryValue);
    });
  }

  Future<void> _clearTasks() async {
    await UserTasksStorage.clear();
    setState(() {
      tasks = [];
    });
  }

  Future<void> _deleteTask(int index) async {
    await UserTasksStorage.deleteTask(index);
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My tasks", style: TextStyle(color: Colors.white)),
        backgroundColor: _primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: tasks.isEmpty
          ? Center(
        child: Text(
          'No tasks yet...',
          style: TextStyle(
              fontSize: 25,
              color: _primaryColor,
              fontWeight: FontWeight.bold),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            elevation: 3,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _secondaryColor,
                child: Text('${index + 1}',
                    style: TextStyle(color: Colors.black)),
              ),
              title: Text(
                task['task'] ?? '',
                style: const TextStyle(fontSize: 16),
              ),
              subtitle: Text(
                task['category'] ?? '',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Червоний градієнт для хрестика
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE57373), Color(0xFFF06292)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => _deleteTask(index),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Градієнт теми для галочки
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _secondaryColor.withOpacity(0.8),
                          _primaryColor.withOpacity(0.8)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: () async {
                        final category = task['category'] ?? '';
                        await UserTasksStorage.incrementCompleted(category);
                        await UserTasksStorage.deleteTask(index);
                        _loadTasks();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
