import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Color _primaryColor = Colors.deepPurple;

  final Map<String, Color> colorOptions = {
    'Purple': Colors.deepPurple,
    'Blue': Colors.blue,
    'Cyan': Colors.cyan,
    'Teal': Colors.teal,
  };

  @override
  void initState() {
    super.initState();
    _loadColor();
  }

  Future<void> _loadColor() async {
    final prefs = await SharedPreferences.getInstance();
    int colorValue = prefs.getInt('primaryColor') ?? Colors.deepPurple.value;
    setState(() {
      _primaryColor = Color(colorValue);
    });
  }

  Future<void> _changeColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('primaryColor', color.value);
    setState(() {
      _primaryColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: _primaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: colorOptions.entries.map((entry) {
          return Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: entry.value),
              title: Text(entry.key),
              trailing: _primaryColor == entry.value
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                _changeColor(entry.value);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
