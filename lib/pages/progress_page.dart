import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'users_tasks.dart';

class ProgressPage extends StatefulWidget {
  final Color primaryColor;
  final Color secondaryColor;

  const ProgressPage({super.key, required this.primaryColor, required this.secondaryColor});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  final List<String> categories = [
    'Sport',
    'Fun',
    'Creative',
    'Emotions',
    'Healthy\nHabit',
    'Research',
    'Science',
    'Social',
  ];

  Future<List<CategoryProgress>> _loadProgress() async {
    List<CategoryProgress> tempData = [];
    for (var category in categories) {
      String cleanCategory = category.replaceAll('\n', ' ');
      int completed = await UserTasksStorage.getCompleted(cleanCategory);
      tempData.add(CategoryProgress(category, completed));
    }
    return tempData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<CategoryProgress>>(
          future: _loadProgress(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Помилка завантаження: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Немає даних'));
            } else {
              final data = snapshot.data!;
              return SfCartesianChart(
                primaryXAxis: CategoryAxis(
                  majorGridLines: const MajorGridLines(width: 0),
                  labelRotation: 45,
                  labelIntersectAction: AxisLabelIntersectAction.rotate45,
                ),
                primaryYAxis: NumericAxis(
                  minimum: 0,
                  interval: 1.7,
                  majorGridLines: const MajorGridLines(width: 0.5),
                ),
                tooltipBehavior: TooltipBehavior(enable: true),
                series: <CartesianSeries<CategoryProgress, String>>[
                  ColumnSeries<CategoryProgress, String>(
                    dataSource: data,
                    xValueMapper: (CategoryProgress progress, _) => progress.category,
                    yValueMapper: (CategoryProgress progress, _) => progress.completed,
                    gradient: LinearGradient(
                      colors: [widget.secondaryColor, widget.primaryColor],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    animationDuration: 1000,
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}

class CategoryProgress {
  final String category;
  final int completed;

  CategoryProgress(this.category, this.completed);
}
