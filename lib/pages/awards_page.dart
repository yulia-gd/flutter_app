import 'package:flutter/material.dart';
import 'users_tasks.dart';
import 'sport_challenges.dart';
import 'fun_challenges.dart';
import 'creative_challenges.dart';
import 'emotions_challenges.dart';
import 'healthy_habit_challenges.dart';
import 'research_challenges.dart';
import 'science_challenges.dart';
import 'social_challenges.dart';

Future<int> _getTotalTasks(String category) async {
  switch (category) {
    case 'Sport':
      return sportChallenges.length;
    case 'Fun':
      return funChallenges.length;
    case 'Creative':
      return creativeChallenges.length;
    case 'Emotions':
      return emotionsChallenges.length;
    case 'Healthy Habit':
      return healthyHabitChallenges.length;
    case 'Research':
      return researchChallenges.length;
    case 'Science':
      return scienceChallenges.length;
    case 'Social':
      return socialChallenges.length;
    default:
      return 0;
  }
}


class AwardsPage extends StatefulWidget {
  final Color primaryColor;
  final Color secondaryColor;

  const AwardsPage({
    super.key,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  State<AwardsPage> createState() => _AwardsPageState();
}

class _AwardsPageState extends State<AwardsPage> {
  final List<String> categories = [
    'Sport',
    'Fun',
    'Creative',
    'Emotions',
    'Healthy Habit',
    'Research',
    'Science',
    'Social',
  ];

  Map<String, List<String>> earnedBadges = {};
  int streakDays = 0;

  @override
  void initState() {
    super.initState();
    _loadAwards();
    _loadStreak();
  }

  Future<void> _loadAwards() async {
    Map<String, List<String>> temp = {};

    for (var cat in categories) {
      int completed = await UserTasksStorage.getCompleted(cat);
      int total = await _getTotalTasks(cat);
      debugPrint('$completed $total'); // <-- так правильно
      List<String> badges = [];

      if (completed >= total && total > 0) badges.add('🏆');
      if (completed >= 5) badges.add('⭐');
      if (completed > 0) badges.add('🔥');

      temp[cat] = badges;
    }

    if (mounted) {
      setState(() {
        earnedBadges = temp;
      });
    }
  }

  Future<void> _loadStreak() async {
    streakDays = await UserTasksStorage.getStreakDays();
    setState(() {});
  }



  String _getBadgeDescription(List<String> badges) {
    List<String> descriptions = [];
    if (badges.contains('🏆')) descriptions.add('Completed all tasks in this category');
    if (badges.contains('⭐')) descriptions.add('Completed at least 5 tasks');
    if (badges.contains('🔥')) descriptions.add('Completed at least 1 task');
    return descriptions.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [widget.primaryColor, widget.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Streak days: $streakDays 🔥',
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final badges = earnedBadges[cat] ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: widget.secondaryColor.withOpacity(0.4),
                    child: Text(
                      cat[0],
                      style: const TextStyle(fontSize: 24, color: Colors.black),
                    ),
                  ),
                  title: Text(
                    cat,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: badges.isEmpty
                      ? const Text('No awards 😔')
                      : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: badges
                            .map(
                              (badge) => Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Text(
                              badge,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        )
                            .toList(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getBadgeDescription(badges),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
