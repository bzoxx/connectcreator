import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../theme/app_colors.dart';
import 'creator/creator_home_screen.dart';
import 'creator/creator_apps_screen.dart';
import 'creator/creator_chat_screen.dart';
import 'creator/creator_profile_screen.dart';
import 'sponsor/sponsor_home_screen.dart';
import 'sponsor/sponsor_apps_screen.dart';
import 'sponsor/sponsor_chat_screen.dart';
import 'sponsor/sponsor_profile_screen.dart';

class MainScreen extends StatefulWidget {
  final UserModel user;

  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late List<Widget> _creatorTabs;
  late List<Widget> _sponsorTabs;

  @override
  void initState() {
    super.initState();
    _creatorTabs = [
      CreatorHomeScreen(user: widget.user),
      CreatorAppsScreen(user: widget.user),
      CreatorChatScreen(user: widget.user),
      CreatorProfileScreen(user: widget.user),
    ];
    _sponsorTabs = [
      SponsorHomeScreen(user: widget.user),
      SponsorAppsScreen(user: widget.user),
      SponsorChatScreen(user: widget.user),
      SponsorProfileScreen(user: widget.user),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isCreator = widget.user.role == UserRole.creator;
    final tabs = isCreator ? _creatorTabs : _sponsorTabs;
    final activeColor = isCreator ? AppColors.tealStart : AppColors.coralRed;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          selectedItemColor: activeColor,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(isCreator ? Icons.description_outlined : Icons.folder_open),
              activeIcon: Icon(isCreator ? Icons.description : Icons.folder),
              label: 'My Apps',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Chat',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
