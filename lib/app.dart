import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';
import 'screens/explore/explore_screen.dart';
import 'screens/activity/activity_feed_screen.dart';
import 'screens/chat/group_chat_screen.dart';
import 'screens/more/more_features_screen.dart';
import 'core/constants/app_constants.dart';

class AppMainContainer extends StatefulWidget {
  const AppMainContainer({super.key});

  @override
  State<AppMainContainer> createState() => _AppMainContainerState();
}

class _AppMainContainerState extends State<AppMainContainer> {
  int _currentIndex = 0;

  void _switchToTripsTab() {
    setState(() {
      _currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Responsive: center content on wide screens
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 600;

    final List<Widget> screens = [
      const HomeScreen(),
      ExploreScreen(onNavigateToTrips: _switchToTripsTab),
      const ActivityFeedScreen(tripId: ''),
      const GroupChatScreen(tripId: ''),
      const MoreFeaturesScreen(),
    ];

    Widget body = IndexedStack(
      index: _currentIndex,
      children: screens,
    );

    // On desktop/web, constrain to mobile-style width
    if (isWide) {
      body = Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          child: body,
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: body,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              selectedItemColor: AppConstants.primaryPurple,
              unselectedItemColor: isDark ? Colors.white38 : AppConstants.textMuted,
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.explore_rounded),
                  label: 'Explore',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.notifications_rounded),
                  label: 'Activity',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_rounded),
                  label: 'Chat',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_rounded),
                  label: 'More',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
