import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/search_screen.dart';
import 'screens/pathway_screen.dart';
import 'screens/community_screen.dart';
import 'screens/more_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const IMGBridgeApp(),
    ),
  );
}

class IMGBridgeApp extends StatelessWidget {
  const IMGBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IMG Bridge',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const _AuthRouter(),
    );
  }
}

// Watches AppState and routes between auth and main shell
class _AuthRouter extends StatefulWidget {
  const _AuthRouter();

  @override
  State<_AuthRouter> createState() => _AuthRouterState();
}

class _AuthRouterState extends State<_AuthRouter> {
  bool _showSignup = false;

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AppState>().isLoggedIn;

    if (!loggedIn) {
      return _showSignup
          ? SignupScreen(onGoLogin: () => setState(() => _showSignup = false))
          : LoginScreen(onGoSignup: () => setState(() => _showSignup = true));
    }

    return const MainShell();
  }
}

// Bottom-nav main shell
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _navItems = [
    _NavItem(label: 'Home',      icon: Icons.home_outlined,     activeIcon: Icons.home_rounded),
    _NavItem(label: 'Search',    icon: Icons.search_rounded,     activeIcon: Icons.search_rounded),
    _NavItem(label: 'Pathway',   icon: Icons.route_outlined,     activeIcon: Icons.route_rounded),
    _NavItem(label: 'Community', icon: Icons.group_outlined,     activeIcon: Icons.group_rounded),
    _NavItem(label: 'More',      icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded),
  ];

  final _screens = const [
    DashboardScreen(),
    SearchScreen(),
    PathwayScreen(),
    CommunityScreen(),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final missingDocs = state.missingDocs;

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          backgroundColor: AppTheme.cardBg,
          indicatorColor: AppTheme.brandGreenSurface,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 64,
          destinations: _navItems.asMap().entries.map((entry) {
            final i    = entry.key;
            final item = entry.value;
            // Badge on More tab when docs are missing
            final showBadge = i == 4 && missingDocs > 0;
            return NavigationDestination(
              icon: Badge(
                isLabelVisible: showBadge,
                label: Text('$missingDocs'),
                child: Icon(item.icon, color: AppTheme.textTertiary, size: 22),
              ),
              selectedIcon: Badge(
                isLabelVisible: showBadge,
                label: Text('$missingDocs'),
                child: Icon(item.activeIcon, color: AppTheme.brandGreen, size: 22),
              ),
              label: item.label,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem({required this.label, required this.icon, required this.activeIcon});
}
