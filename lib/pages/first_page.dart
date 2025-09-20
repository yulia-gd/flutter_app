import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'CategoryPage.dart';
import 'userTasks.dart';
import 'progress_page.dart';
import 'profile_page.dart';
import 'awards_page.dart';
import 'settings_page.dart'; // імпорт сторінки налаштувань

class FirstPage extends StatefulWidget {
  const FirstPage({super.key});

  @override
  State<FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<FirstPage> {
  final List<Map<String, String>> categories = const [
    {'name': 'Sport', 'icon': 'assets/sport.png'},
    {'name': 'Fun', 'icon': 'assets/fun.png'},
    {'name': 'Creative', 'icon': 'assets/creative.png'},
    {'name': 'Emotions', 'icon': 'assets/emotions.png'},
    {'name': 'Healthy Habit', 'icon': 'assets/healthy_habit.png'},
    {'name': 'Research', 'icon': 'assets/research.png'},
    {'name': 'Science', 'icon': 'assets/science.png'},
    {'name': 'Social', 'icon': 'assets/social.png'},
  ];

  int _selectedIndex = 1; // Центральна кнопка Quests за замовчуванням
  String _avatarPath = 'assets/av1.png';

  Color _primaryColor = Colors.deepPurple;
  Color _secondaryColor = Colors.deepPurple.shade300;

  final List<String> avatars = [
    'assets/av1.png',
    'assets/av2.png',
    'assets/av3.png',
    'assets/av4.png',
    'assets/av5.png'
  ];

  @override
  void initState() {
    super.initState();
    _loadAvatar();
    _loadColors();
  }

  Future<void> _loadAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    int selectedIndex = prefs.getInt('selected_avatar') ?? 0;
    setState(() {
      _avatarPath = avatars[selectedIndex];
    });
  }

  Future<void> _loadColors() async {
    final prefs = await SharedPreferences.getInstance();
    int primaryValue = prefs.getInt('primaryColor') ?? Colors.deepPurple.value;
    int secondaryValue =
        prefs.getInt('secondaryColor') ?? Colors.deepPurple.shade300.value;

    setState(() {
      _primaryColor = Color(primaryValue);
      _secondaryColor = Color(secondaryValue);
    });
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _questsGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: List.generate(
          categories.length,
              (index) => AnimatedCategoryCard(
            categories[index]['name']!,
            categories[index]['icon']!,
            primaryColor: _primaryColor,
            secondaryColor: _secondaryColor,
          ),
        ),
      ),
    );
  }

  Widget _awardsPage() => AwardsPage(key: UniqueKey(),
    primaryColor: _primaryColor,
    secondaryColor: _secondaryColor,);
  Widget _progressPage() => ProgressPage(
    key: UniqueKey(),
    primaryColor: _primaryColor,
    secondaryColor: _secondaryColor,
  );


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        backgroundColor: _secondaryColor.withOpacity(0.9),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: _primaryColor),
              child: const Center(
                child: Icon(Icons.favorite, color: Colors.white, size: 40),
              ),
            ),
            _drawerItem(Icons.person, "Profile", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePage(primaryColor: _primaryColor,
                    secondaryColor: _secondaryColor)),
              ).then((_) => _loadAvatar());
            }),
            _drawerItem(Icons.emoji_events, "Awards", () {
              _onBottomNavTap(0);
              Navigator.pop(context);
            }),
            _drawerItem(Icons.task, "Today's tasks", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TasksPage()),
              );
            }),
            _drawerItem(Icons.bar_chart, "Progress", () {
              _onBottomNavTap(2);
              Navigator.pop(context);
            }),
            _drawerItem(Icons.settings, "Settings", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              ).then((_) => _loadColors());
            }),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: _primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Quest App", style: TextStyle(color: Colors.white)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfilePage(primaryColor: _primaryColor,
                      secondaryColor: _secondaryColor)),
                ).then((_) => _loadAvatar());
              },
              child: CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage(_avatarPath),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _awardsPage(),
          _questsGrid(),
          _progressPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: _primaryColor,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: "Awards",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: "Quests",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Progress",
          ),
        ],
      ),
    );
  }

  ListTile _drawerItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
      ),
      onTap: onTap,
    );
  }
}

class AnimatedCategoryCard extends StatefulWidget {
  final String title;
  final String imagePath;
  final Color primaryColor;
  final Color secondaryColor;

  const AnimatedCategoryCard(
      this.title,
      this.imagePath, {
        super.key,
        required this.primaryColor,
        required this.secondaryColor,
      });

  @override
  State<AnimatedCategoryCard> createState() => _AnimatedCategoryCardState();
}

class _AnimatedCategoryCardState extends State<AnimatedCategoryCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CategoryPage(title: widget.title, )),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: widget.secondaryColor,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(
                  widget.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              Container(
                height: 36,
                width: double.infinity,
                color: widget.primaryColor.withOpacity(0.9),
                alignment: Alignment.center,
                child: Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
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
            ],
          ),
        ),
      ),
    );
  }
}
