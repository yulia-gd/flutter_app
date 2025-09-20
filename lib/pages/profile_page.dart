import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  final Color primaryColor;
  final Color secondaryColor;

  const ProfilePage({
    super.key,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _selectedAvatar = 0;
  bool _showAvatarPicker = false;
  bool _isEditingName = false;
  final TextEditingController _usernameController = TextEditingController();

  final List<String> avatars = [
    'assets/av1.png',
    'assets/av2.png',
    'assets/av3.png',
    'assets/av4.png',
    'assets/av5.png'
  ];

  static const _prefsKeyAvatar = 'selected_avatar';
  static const _prefsKeyUsername = 'username';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedAvatar = prefs.getInt(_prefsKeyAvatar) ?? 0;
      _usernameController.text = prefs.getString(_prefsKeyUsername) ?? 'Username';
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefsKeyAvatar, _selectedAvatar);
    await prefs.setString(_prefsKeyUsername, _usernameController.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Changes saved!')),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: widget.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.primaryColor, widget.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: AssetImage(avatars[_selectedAvatar]),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _showAvatarPicker = !_showAvatarPicker;
                          });
                        },
                        child: const CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.edit, color: Colors.black, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _isEditingName
                        ? SizedBox(
                      width: 180,
                      child: TextField(
                        controller: _usernameController,
                        autofocus: true,
                        onSubmitted: (_) {
                          setState(() {
                            _isEditingName = false;
                          });
                        },
                        decoration: const InputDecoration(
                          filled: true,
                          fillColor: Colors.white70,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    )
                        : Text(
                      _usernameController.text,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isEditingName = !_isEditingName;
                        });
                      },
                      child: const Icon(Icons.edit, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_showAvatarPicker)
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: avatars.length,
                      itemBuilder: (context, index) {
                        bool isSelected = _selectedAvatar == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedAvatar = index;
                              _showAvatarPicker = false;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            padding: isSelected ? const EdgeInsets.all(4) : EdgeInsets.zero,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? Colors.yellowAccent : Colors.transparent,
                                width: 3,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 5,
                                  offset: Offset(2, 3),
                                )
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundImage: AssetImage(avatars[index]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
