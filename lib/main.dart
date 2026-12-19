import 'package:flutter/material.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'screens/mobile_adaptive_ai_screen.dart';
import 'screens/mobile_auth_screen.dart';
import 'screens/mobile_badges_screen.dart';
import 'screens/mobile_profile_screen.dart';
import 'services/nexed_mobile_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexedApp());
}

class NexedApp extends StatelessWidget {
  const NexedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeNotifier,
      builder: (context, currentThemeMode, _) {
        return MaterialApp(
          title: 'NexedAI Mobile',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentThemeMode,
          home: const NexedMobileRoot(),
        );
      },
    );
  }
}

class NexedMobileRoot extends StatefulWidget {
  const NexedMobileRoot({super.key});

  @override
  State<NexedMobileRoot> createState() => _NexedMobileRootState();
}

class _NexedMobileRootState extends State<NexedMobileRoot> {
  NexedUser? _user;
  bool _isBootstrapping = true;
  bool _isLoadingGamification = false;
  int _currentIndex = 0;

  NexedUserStats _stats = const NexedUserStats(
    totalXp: 0,
    weeklyXp: 0,
    streakDays: 0,
    level: 'Lvl 1 • Novice',
  );
  List<NexedBadgeItem> _badges = [];

  @override
  void initState() {
    super.initState();
    _restoreUserSession();
  }

  Future<void> _restoreUserSession() async {
    final restored = await NexedMobileService.restoreSession();
    if (!mounted) return;
    setState(() {
      _user = restored;
      _isBootstrapping = false;
    });
    if (restored != null) {
      _loadStatsAndBadges();
    }
  }

  Future<void> _loadStatsAndBadges() async {
    setState(() => _isLoadingGamification = true);
    final res = await NexedMobileService.fetchStatsAndBadges();
    if (!mounted) return;
    setState(() {
      _stats = res.stats;
      _badges = res.badges;
      _isLoadingGamification = false;
    });
  }

  void _handleAuthenticated(NexedUser user) {
    setState(() {
      _user = user;
      _currentIndex = 0;
    });
    _loadStatsAndBadges();
  }

  Future<void> _handleLogout() async {
    await NexedMobileService.logout();
    if (!mounted) return;
    setState(() {
      _user = null;
      _badges = [];
      _currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isBootstrapping) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_user == null) {
      return MobileAuthScreen(onAuthenticated: _handleAuthenticated);
    }

    final isDark = AppColors.isDark(context);
    final titles = ['Belajar Adaptif AI', 'Lencana & XP', 'Profil Saya'];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.buttonPrimary(isDark),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.buttonText(isDark),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titles[_currentIndex],
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Text(
                  'NEXED AI • ${_stats.totalXp} XP',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMutedColor(isDark),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: AppTheme.toggleTheme,
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            icon: Icon(
              isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              size: 18,
              color: isDark ? AppColors.amberBadge : AppColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          MobileAdaptiveAiScreen(
            user: _user!,
            onActivityLogged: _loadStatsAndBadges,
          ),
          MobileBadgesScreen(
            stats: _stats,
            badges: _badges,
            isLoading: _isLoadingGamification,
            onRefresh: _loadStatsAndBadges,
          ),
          MobileProfileScreen(
            user: _user!,
            stats: _stats,
            onLogout: _handleLogout,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) {
          setState(() => _currentIndex = idx);
          if (idx == 1) _loadStatsAndBadges();
        },
        backgroundColor: AppColors.surface(isDark),
        indicatorColor: AppColors.pillBg(isDark),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Belajar AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium_rounded),
            label: 'Lencana',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
