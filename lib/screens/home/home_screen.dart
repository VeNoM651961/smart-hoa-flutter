import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/glass_container.dart';
import 'news_feed_screen.dart';
import 'requests_screen.dart';
import 'polls_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const NewsFeedScreen(),
    const RequestsScreen(),
    const PollsScreen(),
    const MapScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Важно для градиента
        appBar: AppBar(
          title: const Text('Умное ОСИ'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Stack(
          children: [
            // Текущая страница
            _pages[_currentIndex],
            
            // Плавающий стеклянный Navigation Bar
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                borderRadius: 30,
                blurRadius: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNavItem(Icons.newspaper_rounded, 'Новости', 0),
                    _buildNavItem(Icons.build_rounded, 'Заявки', 1),
                    _buildNavItem(Icons.how_to_vote_rounded, 'Опросы', 2),
                    _buildNavItem(Icons.map_rounded, 'Карта', 3),
                    _buildNavItem(Icons.person_rounded, 'Профиль', 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryPurple.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryPurple : AppTheme.textSecondary,
              size: isSelected ? 26 : 24,
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: isSelected ? AppTheme.primaryPurple : AppTheme.textSecondary,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
