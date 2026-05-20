import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';
import '../../auth/presentation/auth_providers.dart';

class StudentSettingsScreen extends ConsumerStatefulWidget {
  const StudentSettingsScreen({super.key});

  @override
  ConsumerState<StudentSettingsScreen> createState() => _StudentSettingsScreenState();
}

class _StudentSettingsScreenState extends ConsumerState<StudentSettingsScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late String _gender;

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    final student = ref.read(studentsProvider).firstWhere(
          (s) => s.userId == user?.id,
          orElse: () => Student(id: '', userId: '', name: user?.name ?? '', email: user?.email ?? '', avatarUrl: '', NISN: '', gender: 'Laki-laki', address: ''),
        );

    _nameController = TextEditingController(text: student.name);
    _emailController = TextEditingController(text: student.email);
    _addressController = TextEditingController(text: student.address);
    _gender = student.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile(Student student) async {
    if (_profileFormKey.currentState!.validate()) {
      // 1. Update Auth AppUser (Name, Email)
      await ref.read(authProvider.notifier).updateProfile(
            _nameController.text,
            _emailController.text,
          );

      // 2. Update Student Database entry (Name, Email, Gender, Address)
      final updatedStudent = student.copyWith(
        name: _nameController.text,
        email: _emailController.text,
        gender: _gender,
        address: _addressController.text,
      );
      ref.read(studentsProvider.notifier).updateStudent(updatedStudent);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil saya berhasil diperbarui'),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _updatePassword() async {
    if (_passwordFormKey.currentState!.validate()) {
      if (_newPasswordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Konfirmasi password tidak cocok'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final success = await ref.read(authProvider.notifier).changePassword(
            _oldPasswordController.text,
            _newPasswordController.text,
          );

      if (!mounted) return;

      if (success) {
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password berhasil diubah'),
            backgroundColor: Colors.teal,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password lama salah'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final students = ref.watch(studentsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 850;

    final user = authState.user;
    if (user == null) return const SizedBox();

    final student = students.firstWhere(
      (s) => s.userId == user.id,
      orElse: () => Student(id: '', userId: user.id, name: user.name, email: user.email, avatarUrl: '', NISN: '', gender: 'Laki-laki', address: ''),
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Pengaturan Akun',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 24),

          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _buildProfileCard(student, isDark, authState.isLoading),
                          const SizedBox(height: 20),
                          _buildThemeCard(themeMode, isDark),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildPasswordCard(isDark, authState.isLoading),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _buildProfileCard(student, isDark, authState.isLoading),
                    const SizedBox(height: 20),
                    _buildPasswordCard(isDark, authState.isLoading),
                    const SizedBox(height: 20),
                    _buildThemeCard(themeMode, isDark),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(Student student, bool isDark, bool isLoading) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _profileFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, color: AppTheme.secondaryLight),
                  const SizedBox(width: 10),
                  Text(
                    'Ubah Profil Data Diri',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark ? Colors.white : AppTheme.textLightPrimary,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              TextFormField(
                controller: _nameController,
                validator: (val) => Validators.validateRequired(val, 'Nama Lengkap'),
                enabled: !isLoading,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                validator: Validators.validateEmail,
                enabled: !isLoading,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              // Gender selector
              Text('Jenis Kelamin', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              StatefulBuilder(
                builder: (context, setRadioState) => Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Laki-laki', style: TextStyle(fontSize: 14)),
                        value: 'Laki-laki',
                        groupValue: _gender,
                        onChanged: isLoading
                            ? null
                            : (val) {
                                if (val != null) {
                                  setRadioState(() => _gender = val);
                                  setState(() => _gender = val);
                                }
                              },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Perempuan', style: TextStyle(fontSize: 14)),
                        value: 'Perempuan',
                        groupValue: _gender,
                        onChanged: isLoading
                            ? null
                            : (val) {
                                if (val != null) {
                                  setRadioState(() => _gender = val);
                                  setState(() => _gender = val);
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                validator: (val) => Validators.validateRequired(val, 'Alamat'),
                enabled: !isLoading,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Alamat Rumah',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : () => _updateProfile(student),
                  child: isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Simpan Perubahan', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordCard(bool isDark, bool isLoading) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _passwordFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, color: Colors.redAccent),
                  const SizedBox(width: 10),
                  Text(
                    'Ganti Password',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark ? Colors.white : AppTheme.textLightPrimary,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              TextFormField(
                controller: _oldPasswordController,
                obscureText: _obscureOld,
                validator: Validators.validatePassword,
                enabled: !isLoading,
                decoration: InputDecoration(
                  labelText: 'Password Lama',
                  prefixIcon: const Icon(Icons.lock_open_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureOld ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscureOld = !_obscureOld),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _newPasswordController,
                obscureText: _obscureNew,
                validator: Validators.validatePassword,
                enabled: !isLoading,
                decoration: InputDecoration(
                  labelText: 'Password Baru',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                validator: Validators.validatePassword,
                enabled: !isLoading,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password Baru',
                  prefixIcon: const Icon(Icons.verified_user_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _updatePassword,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  child: isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Perbarui Password', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeCard(ThemeMode themeMode, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.palette_outlined, color: AppTheme.secondaryLight),
                const SizedBox(width: 10),
                const Text(
                  'Tema & Tampilan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Mode Gelap'),
                Switch(
                  value: themeMode == ThemeMode.dark || (themeMode == ThemeMode.system && isDark),
                  onChanged: (val) {
                    ref.read(themeProvider.notifier).toggleTheme();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
