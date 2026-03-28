import 'package:flutter/material.dart';
import 'character_list_screen.dart';
import 'favorites_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Stack(
        children: [
          Offstage(
            offstage: _currentIndex != 0,
            child: const CharacterListScreen(),
          ),
          if (_currentIndex == 1) const FavoritesScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        color: const Color(0xFF1B1B25), // Match screenshot dark bar
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Home icon
                GestureDetector(
                  onTap: () => setState(() => _currentIndex = 0),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(
                      Icons.home,
                      color: _currentIndex == 0 ? Colors.white : Colors.white54,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Hashtag / Favorites
                GestureDetector(
                  onTap: () => setState(() => _currentIndex = 1),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(
                      Icons.tag,
                      color: _currentIndex == 1 ? Colors.white : Colors.white54,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Purple FAB → next page / scroll to top
                GestureDetector(
                  onTap: () => setState(() => _currentIndex = 0),
                  child: Container(
                    width: 60,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7B61FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.arrow_forward, color: Colors.white, size: 28),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
