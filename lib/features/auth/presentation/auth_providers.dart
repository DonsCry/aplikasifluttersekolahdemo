import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/database/mock_database.dart';
import '../../../shared/domain/models.dart';

class AuthState {
  final AppUser? user;
  final bool isLoading;
  final String? errorMessage;
  final String? token;

  AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.token,
  });

  AuthState copyWith({
    AppUser? user,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? token,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      token: clearUser ? null : (token ?? this.token),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  final MockDatabase _db = MockDatabase();

  @override
  AuthState build() {
    checkAuthStatus();
    return AuthState();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token');

    if (savedToken != null && savedToken.startsWith('jwt_')) {
      final parts = savedToken.split('_');
      if (parts.length >= 3) {
        final userId = parts[2];
        final user = _db.getUserById(userId);
        if (user != null) {
          state = state.copyWith(
            user: user,
            token: savedToken,
            isLoading: false,
          );
          return;
        }
      }
    }
    state = state.copyWith(isLoading: false, clearUser: true);
  }

  Future<bool> login(String email, String password, bool rememberMe) async {
    state = state.copyWith(isLoading: true, clearError: true);
    
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 1200));

    final result = _db.authenticate(email, password);
    if (result != null) {
      final user = result['user'] as AppUser;
      final token = result['token'] as String;

      if (rememberMe) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('remembered_email', email);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('remembered_email');
      }

      state = state.copyWith(
        user: user,
        token: token,
        isLoading: false,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Email atau password salah',
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    
    // Simulate delay
    await Future.delayed(const Duration(milliseconds: 600));
    state = AuthState();
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (state.user == null) return false;
    
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 800));

    final success = _db.updatePassword(state.user!.id, oldPassword, newPassword);
    state = state.copyWith(isLoading: false);
    return success;
  }

  Future<void> updateProfile(String name, String email) async {
    if (state.user == null) return;
    
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 600));

    _db.updateUserProfile(state.user!.id, name, email);
    
    // Refresh user state
    final updatedUser = _db.getUserById(state.user!.id);
    state = state.copyWith(
      user: updatedUser,
      isLoading: false,
    );
  }
}

// Global Auth Provider using modern NotifierProvider
final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});

// Theme Mode Provider using modern NotifierProvider
class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadTheme();
    return ThemeMode.system;
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_theme');
    if (isDark != null) {
      state = isDark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (state == ThemeMode.dark) {
      state = ThemeMode.light;
      await prefs.setBool('is_dark_theme', false);
    } else {
      state = ThemeMode.dark;
      await prefs.setBool('is_dark_theme', true);
    }
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});
