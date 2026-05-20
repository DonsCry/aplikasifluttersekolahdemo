import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_providers.dart';

class AdminShellLayout extends ConsumerWidget {
  final Widget child;
  const AdminShellLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;
    
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final user = authState.user;

    final navigationItems = [
      {
        'title': 'Dashboard',
        'icon': Icons.dashboard_rounded,
        'route': '/admin/dashboard',
      },
      {
        'title': 'Manajemen Murid',
        'icon': Icons.people_alt_rounded,
        'route': '/admin/students',
      },
      {
        'title': 'Manajemen Kelas',
        'icon': Icons.class_rounded,
        'route': '/admin/classes',
      },
      {
        'title': 'Kelola Absensi',
        'icon': Icons.fact_check_rounded,
        'route': '/admin/attendance',
      },
      {
        'title': 'Pengaturan',
        'icon': Icons.settings_rounded,
        'route': '/admin/settings',
      },
    ];

    Widget buildNavList() {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        children: [
          // Logo Area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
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
                        'Admin Portal',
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

          // Menu Items
          ...navigationItems.map((item) {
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
                onTap: () {
                  context.go(item['route'] as String);
                  if (!isWide) {
                    Navigator.of(context).pop(); // Close drawer on mobile
                  }
                },
              ),
            );
          }),

          const SizedBox(height: 40),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 16),

          // Theme Switch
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

          // Logout Button
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: const Text(
                'Keluar',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                _showLogoutDialog(context, ref);
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: isDark ? AppTheme.cardDark : AppTheme.bgLight,
              child: SafeArea(child: buildNavList()),
            ),
      appBar: isWide
          ? null
          : AppBar(
              title: Text(
                navigationItems.firstWhere((element) => element['route'] == currentRoute, orElse: () => {'title': 'Dashboard'})['title'] as String,
              ),
              actions: [
                if (user != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: isDark ? Colors.white24 : Colors.grey[300],
                      backgroundImage: NetworkImage(user.avatarUrl),
                    ),
                  ),
              ],
            ),
      body: Row(
        children: [
          // Sidebar on Desktop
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
              child: SafeArea(child: buildNavList()),
            ),
          
          // Main Panel Content
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: child,
              ),
            ),
          ),
        ],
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
