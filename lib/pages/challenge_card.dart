import 'package:flutter/material.dart';
import 'users_tasks.dart';

class ChallengeCard extends StatelessWidget {
  final String task;
  final String category;
  final List<Color> gradient;
  final int currentIndex;
  final VoidCallback onAction;
  final bool isCompleted; // <-- нове поле

  const ChallengeCard({
    super.key,
    required this.task,
    required this.category,
    required this.gradient,
    required this.currentIndex,
    required this.onAction,
    required this.isCompleted, // <-- додано
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: key,
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  task,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(1, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _actionButton("Done", Colors.lightGreen.shade300),
              _actionButton("Save", Colors.orange.shade300),
              _actionButton("Too hard", Colors.red.shade300),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionButton(String label, Color color) {
    return ElevatedButton(
      onPressed: isCompleted
          ? null
          : () async {
        if (label == "Save") {
          await UserTasksStorage.addTask(task, category);
        } else if (label == "Done") {
          await UserTasksStorage.saveCategoryPosition(category, currentIndex + 1);
          await UserTasksStorage.incrementCompleted(category);
        } else if (label == "Too hard") {
          await UserTasksStorage.saveCategoryPosition(category, currentIndex + 1);
        }
        onAction();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isCompleted ? Colors.grey : color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }
}
