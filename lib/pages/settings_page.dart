import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final List<Map<String, dynamic>> colorThemes = [
    {
      'name': 'Purple Calm',
      'primary': Color(0xFF6A5ACD), // більш м’який фіолетовий
      'secondary': Color(0xFFD8BFD8), // лаванда
    },
    {
      'name': 'Ocean Blue',
      'primary': Color(0xFF4682B4), // стальний синій
      'secondary': Color(0xFFB0E0E6), // пудровий блакитний
    },
    {
      'name': 'Warm Pink',
      'primary': Color(0xFFDB7093), // рожево-червоний
      'secondary': Color(0xFFFFC0CB), // світло-рожевий
    },
    {
      'name': 'Mint Aqua',
      'primary': Color(0xFF20B2AA), // м’ятно-бірюзовий
      'secondary': Color(0xFFAFE9E1), // світло-бірюзовий
    },
  ];


  Color _primaryColor = Colors.deepPurple;
  Color _secondaryColor = Colors.deepPurple.shade200;

  @override
  void initState() {
    super.initState();
    _loadColors();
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

  Future<void> _saveColors(Color primary, Color secondary) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('primaryColor', primary.value);
    await prefs.setInt('secondaryColor', secondary.value);

    setState(() {
      _primaryColor = primary;
      _secondaryColor = secondary;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: Colors.white),),
        backgroundColor: _primaryColor,
          iconTheme: const IconThemeData(color: Colors.white)
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Select App Theme",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...colorThemes.map((theme) {
            bool isSelected = _primaryColor == theme['primary'];
            return GestureDetector(
              onTap: () {
                _saveColors(theme['primary'], theme['secondary']);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme['primary'].withOpacity(0.8)
                      : theme['secondary'].withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? Border.all(color: theme['primary'], width: 2)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      theme['name'],
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: theme['primary'],
                      radius: 12,
                    ),
                    CircleAvatar(
                      backgroundColor: theme['secondary'],
                      radius: 12,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
