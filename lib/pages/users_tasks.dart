import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserTasksStorage {
  static const _tasksKey = 'user_tasks';
  static const _positionsKey = 'category_positions';
  static const _completedKey = 'completed_tasks';
  static const _streakKey = 'streak_days';
  static const _lastDateKey = 'last_task_date';

  static Future<void> addTask(String task, String category) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> tasks = prefs.getStringList(_tasksKey) ?? [];
    tasks.add(jsonEncode({'task': task, 'category': category}));
    await prefs.setStringList(_tasksKey, tasks);

    final positionsJson = prefs.getString(_positionsKey);
    final Map<String, dynamic> positions =
    positionsJson != null ? jsonDecode(positionsJson) : {};
    final currentIndex = (positions[category] as int?) ?? 0;
    positions[category] = currentIndex + 1;
    await prefs.setString(_positionsKey, jsonEncode(positions));

    clear();
    await updateStreak();
  }


  static Future<void> updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final lastDateString = prefs.getString(_lastDateKey);

    if (lastDateString == null) {

      await prefs.setInt(_streakKey, 1);
    } else {
      final lastDate = DateTime.parse(lastDateString);
      final difference = today.difference(lastDate).inDays;

      if (difference == 1) {

        final currentStreak = prefs.getInt(_streakKey) ?? 0;
        await prefs.setInt(_streakKey, currentStreak + 1);
      } else if (difference > 1) {

        await prefs.setInt(_streakKey, 1);
      }

    }


    await prefs.setString(_lastDateKey, today.toIso8601String());
  }

  static Future<int> getStreakDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  static Future<List<Map<String, String>>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> tasks = prefs.getStringList(_tasksKey) ?? [];
    return tasks.map((e) => Map<String, String>.from(jsonDecode(e))).toList();
  }

  static Future<int> loadCategoryPosition(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_positionsKey);
    if (jsonString == null) return 0;
    final Map<String, dynamic> positions = jsonDecode(jsonString);
    return (positions[category] as int?) ?? 0;
  }

  static Future<void> deleteTask(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> tasks = prefs.getStringList(_tasksKey) ?? [];
    if (index >= 0 && index < tasks.length) {
      tasks.removeAt(index);
      await prefs.setStringList(_tasksKey, tasks);
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tasksKey);
    await prefs.remove(_positionsKey);
    await prefs.remove(_completedKey);
    await prefs.remove(_streakKey);
    await prefs.remove(_lastDateKey);
  }

  static Future<void> saveCategoryPosition(String category, int index) async {
    final prefs = await SharedPreferences.getInstance();
    final positionsJson = prefs.getString(_positionsKey);
    final Map<String, dynamic> positions =
    positionsJson != null ? jsonDecode(positionsJson) : {};
    positions[category] = index;
    await prefs.setString(_positionsKey, jsonEncode(positions));
  }

  static Future<void> incrementCompleted(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final completedJson = prefs.getString(_completedKey);
    final Map<String, dynamic> completed =
    completedJson != null ? jsonDecode(completedJson) : {};

    final currentCount = (completed[category] as int?) ?? 0;
    completed[category] = currentCount + 1;

    await prefs.setString(_completedKey, jsonEncode(completed));
  }

  static Future<int> getCompleted(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final completedJson = prefs.getString(_completedKey);
    if (completedJson == null) return 0;
    final Map<String, dynamic> completed = jsonDecode(completedJson);
    return (completed[category] as int?) ?? 0;
  }
}
