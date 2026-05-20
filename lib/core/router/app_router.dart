import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/admin/presentation/admin_shell_layout.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/admin/presentation/admin_students_screen.dart';
import '../../features/admin/presentation/admin_classes_screen.dart';
import '../../features/admin/presentation/admin_attendance_screen.dart';
import '../../features/admin/presentation/admin_settings_screen.dart';
import '../../features/student/presentation/student_shell_layout.dart';
import '../../features/student/presentation/student_dashboard_screen.dart';
import '../../features/student/presentation/student_profile_screen.dart';
import '../../features/student/presentation/student_attendance_screen.dart';
import '../../features/student/presentation/student_schedule_screen.dart';
import '../../features/student/presentation/student_settings_screen.dart';
import '../../shared/domain/models.dart';

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, __) {
      notifyListeners();
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final routerNotifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: routerNotifier,
    redirect: (context, state) {
      // Re-read the latest authentication state
      final currentAuth = ref.read(authProvider);
      final isLoggedIn = currentAuth.user != null;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn) {
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn) {
        if (currentAuth.user!.role == UserRole.admin) {
          return '/admin/dashboard';
        } else {
          return '/student/dashboard';
        }
      }

      final isAdminRoute = state.matchedLocation.startsWith('/admin');
      final isStudentRoute = state.matchedLocation.startsWith('/student');

      if (isAdminRoute && currentAuth.user!.role != UserRole.admin) {
        return '/student/dashboard';
      }

      if (isStudentRoute && currentAuth.user!.role != UserRole.student) {
        return '/admin/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      // Admin Layout Shell
      ShellRoute(
        builder: (context, state, child) => AdminShellLayout(child: child),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/students',
            builder: (context, state) => const AdminStudentsScreen(),
          ),
          GoRoute(
            path: '/admin/classes',
            builder: (context, state) => const AdminClassesScreen(),
          ),
          GoRoute(
            path: '/admin/attendance',
            builder: (context, state) => const AdminAttendanceScreen(),
          ),
          GoRoute(
            path: '/admin/settings',
            builder: (context, state) => const AdminSettingsScreen(),
          ),
        ],
      ),
      // Student Layout Shell
      ShellRoute(
        builder: (context, state, child) => StudentShellLayout(child: child),
        routes: [
          GoRoute(
            path: '/student/dashboard',
            builder: (context, state) => const StudentDashboardScreen(),
          ),
          GoRoute(
            path: '/student/profile',
            builder: (context, state) => const StudentProfileScreen(),
          ),
          GoRoute(
            path: '/student/attendance',
            builder: (context, state) => const StudentAttendanceScreen(),
          ),
          GoRoute(
            path: '/student/schedule',
            builder: (context, state) => const StudentScheduleScreen(),
          ),
          GoRoute(
            path: '/student/settings',
            builder: (context, state) => const StudentSettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
