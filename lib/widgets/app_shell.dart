import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../screens/home_screen.dart';
import '../screens/challenges_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/notifications_screen.dart';
import 'offline_banner.dart';

const _navRailWidth = 280.0;
const _maxContentWidth = 700.0;

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  static const _screens = <Widget>[
    HomeScreen(),
    ChallengesScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  static const _titles = ['Home', 'Challenges', 'Profile', 'Settings'];

  static const _navItems = [
    (icon: Icons.home_rounded, selectedIcon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.emoji_events_outlined, selectedIcon: Icons.emoji_events_rounded, label: 'Challenges'),
    (icon: Icons.person_outline, selectedIcon: Icons.person_rounded, label: 'Profile'),
    (icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: 'Settings'),
  ];

  void _openNotifications() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationProvider>().unreadCount;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 768) {
          return _buildDesktop(context, unread);
        }
        return _buildMobile(context, unread);
      },
    );
  }

  Widget _buildMobile(BuildContext context, int unread) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: _openNotifications,
          ),
        ],
      ),
      body: OfflineBanner(
        child: SafeArea(
          child: Center(
            child: SizedBox(
              width: _maxContentWidth,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _screens[_selectedIndex],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: _navItems.map((item) => NavigationDestination(
          icon: Icon(item.icon),
          selectedIcon: Icon(item.selectedIcon),
          label: item.label,
        )).toList(),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context, int unread) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: _navRailWidth,
              child: NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (i) => setState(() => _selectedIndex = i),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  child: Text('Challo', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ),
                trailing: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: IconButton(
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                    onPressed: _openNotifications,
                  ),
                ),
                destinations: _navItems.map((item) => NavigationRailDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: Text(item.label),
                )).toList(),
              ),
            ),
            const VerticalDivider(width: 1),
              Expanded(
                child: OfflineBanner(
                  child: Center(
                    child: SizedBox(
                      width: _maxContentWidth,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _screens[_selectedIndex],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}