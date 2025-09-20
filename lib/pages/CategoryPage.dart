import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hello_world_app/pages/users_tasks.dart';
import 'challenge_card.dart';
import 'sport_challenges.dart';
import 'fun_challenges.dart';
import 'creative_challenges.dart';
import 'emotions_challenges.dart';
import 'healthy_habit_challenges.dart';
import 'research_challenges.dart';
import 'science_challenges.dart';
import 'social_challenges.dart';

class CategoryPage extends StatefulWidget {
  final String title;

  const CategoryPage({super.key, required this.title});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}
class _CategoryPageState extends State<CategoryPage> {
  int _currentIndex = 0;
  late List<Map<String, String>> challenges;
  bool _isCompleted = false;

  Color _primaryColor = Colors.deepPurple;
  Color _secondaryColor = Colors.deepPurple.shade200;

  final List<List<Color>> defaultGradients = [
    [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
    [Colors.pink.shade400, Colors.deepPurple.shade400],
    [Colors.teal.shade400, Colors.green.shade400],
    [Colors.orange.shade400, Colors.red.shade400],
    [Colors.blue.shade300, Colors.purple.shade600],
    [Colors.yellow.shade600, Colors.orange.shade600],
    [Colors.cyan.shade400, Colors.blue.shade700],
    [Colors.purple.shade300, Colors.indigo.shade400],
  ];

  @override
  void initState() {
    super.initState();
    _loadColors();
    challenges = _getChallengesForCategory(widget.title);
    _checkCompletedStatus();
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

  Future<void> _checkCompletedStatus() async {
    final completed = await UserTasksStorage.loadCategoryPosition(widget.title);
    final total = challenges.length;

    if (!mounted) return;

    if (completed >= total) {
      setState(() {
        _isCompleted = true;
        _currentIndex = challenges.length - 1;
      });
      Future.microtask(() => _showCompletedDialog());
    } else {
      setState(() {
        _currentIndex = completed % challenges.length;
      });
    }
  }

  void _showCompletedDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Congratulations!'),
        content: const Text('You have completed all tasks in this category.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  List<Map<String, String>> _getChallengesForCategory(String title) {
    switch (title) {
      case 'Sport':
        return sportChallenges;
      case 'Fun':
        return funChallenges;
      case 'Creative':
        return creativeChallenges;
      case 'Emotions':
        return emotionsChallenges;
      case 'Healthy Habit':
        return healthyHabitChallenges;
      case 'Research':
        return researchChallenges;
      case 'Science':
        return scienceChallenges;
      case 'Social':
        return socialChallenges;
      default:
        return [{'task': 'no tasks'}];
    }
  }

  Future<void> _nextChallenge() async {
    if (_isCompleted) return;

    final completed = await UserTasksStorage.loadCategoryPosition(widget.title);
    final total = challenges.length;

    if (completed >= total) {
      _showCompletedDialog();
      return;
    }

    if (_currentIndex < challenges.length - 1) {
      setState(() {
        _currentIndex++;
      });
      UserTasksStorage.saveCategoryPosition(widget.title, _currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (challenges.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Немає завдань у цій категорії.')),
      );
    }

    final challenge = challenges[_currentIndex];
    final gradient = defaultGradients[_currentIndex % defaultGradients.length];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        backgroundColor: _primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: (child, animation) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: ChallengeCard(
                  key: ValueKey(_currentIndex),
                  task: challenge['task']!,
                  category: widget.title,
                  gradient: gradient,
                  currentIndex: _currentIndex,
                  onAction: _nextChallenge,
                  isCompleted: _isCompleted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
