import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_providers.dart';

class StudentShellLayout extends ConsumerWidget {
  final Widget child;
  const StudentShellLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final user = ref.watch(authProvider).user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;
    
    final currentRoute = GoRouterState.of(context).matchedLocation;

    final navItems = [
      {
        'title': 'Beranda',
        'icon': Icons.home_rounded,
        'route': '/student/dashboard',
      },
      {
        'title': 'Jadwal',
        'icon': Icons.calendar_today_rounded,
        'route': '/student/schedule',
      },
      {
        'title': 'Absensi Saya',
        'icon': Icons.assignment_turned_in_rounded,
        'route': '/student/attendance',
      },
      {
        'title': 'Profil',
        'icon': Icons.person_rounded,
        'route': '/student/profile',
      },
      {
        'title': 'Pengaturan',
        'icon': Icons.settings_rounded,
        'route': '/student/settings',
      },
    ];

    int getCurrentIndex() {
      final index = navItems.indexWhere((item) => item['route'] == currentRoute);
      return index == -1 ? 0 : index;
    }

    Widget buildSidebar() {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.secondaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.school_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SchoolHub',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Portal Murid',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 24),
          ...navItems.map((item) {
            final isSelected = currentRoute == item['route'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(
                  item['icon'] as IconData,
                  color: isSelected
                      ? (isDark ? Colors.white : AppTheme.primaryLight)
                      : (isDark ? Colors.grey : Colors.grey[700]),
                ),
                title: Text(
                  item['title'] as String,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? (isDark ? Colors.white : AppTheme.textLightPrimary)
                        : (isDark ? AppTheme.textDarkSecondary : AppTheme.textLightSecondary),
                  ),
                ),
                tileColor: isSelected
                    ? (isDark ? AppTheme.primaryLight.withOpacity(0.2) : AppTheme.primaryLight.withOpacity(0.1))
                    : Colors.transparent,
                onTap: () => context.go(item['route'] as String),
              ),
            );
          }),
          const SizedBox(height: 40),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Mode Gelap', style: TextStyle(fontSize: 14)),
            value: themeMode == ThemeMode.dark || (themeMode == ThemeMode.system && isDark),
            onChanged: (val) {
              ref.read(themeProvider.notifier).toggleTheme();
            },
            secondary: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              size: 20,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text('Keluar', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: () => _showLogoutDialog(context, ref),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(
              title: Text(
                navItems[getCurrentIndex()]['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
              centerTitle: false,
              actions: [
                if (user != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(user.avatarUrl),
                    ),
                  ),
              ],
            ),
      body: Row(
        children: [
          if (isWide)
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: isDark ? AppTheme.cardDark : Colors.white,
                border: Border(
                  right: BorderSide(
                    color: isDark ? Colors.white.withOpacity(0.06) : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(child: buildSidebar()),
            ),
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: child,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withOpacity(0.4) : Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: getCurrentIndex(),
                elevation: 0,
                backgroundColor: isDark ? AppTheme.cardDark : Colors.white,
                indicatorColor: isDark ? AppTheme.primaryLight.withOpacity(0.3) : AppTheme.primaryLight.withOpacity(0.15),
                destinations: navItems.map((item) {
                  return NavigationDestination(
                    icon: Icon(item['icon'] as IconData),
                    label: item['title'] as String,
                  );
                }).toList(),
                onDestinationSelected: (index) {
                  context.go(navItems[index]['route'] as String);
                },
              ),
            ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Konfirmasi Keluar'),
          content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await ref.read(authProvider.notifier).logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                minimumSize: const Size(80, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Keluar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
