import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';
import '../../auth/presentation/auth_providers.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final students = ref.watch(studentsProvider);
    final classes = ref.watch(classesProvider);
    
    final user = authState.user;
    if (user == null) return const SizedBox();

    // Find student
    final student = students.firstWhere(
      (s) => s.userId == user.id,
      orElse: () => Student(
        id: '',
        userId: user.id,
        name: user.name,
        email: user.email,
        avatarUrl: user.avatarUrl,
        NISN: '-',
        gender: '-',
        address: '-',
      ),
    );

    // Find class
    final classRoom = student.classId != null
        ? classes.firstWhere((c) => c.id == student.classId, orElse: () => ClassRoom(id: '', name: 'Belum diassign', grade: '', studentIds: []))
        : null;

    void changeAvatar() {
      // Simulate profile photo uploading by changing Dicebear avatar seed randomly
      final seeds = ['John', 'Sarah', 'Ahmad', 'Budi', 'Rian', 'Lisa', 'Kevin', 'David', 'Jane'];
      final newSeed = seeds[Random().nextInt(seeds.length)];
      final newUrl = 'https://api.dicebear.com/7.x/adventurer/svg?seed=$newSeed';
      
      final updated = student.copyWith(avatarUrl: newUrl);
      ref.read(studentsProvider.notifier).updateStudent(updated);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diunggah (simulasi)!'),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    return SingleChildScrollView(
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // Profile Photo Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 54,
                            backgroundColor: AppTheme.secondaryLight.withOpacity(0.2),
                            backgroundImage: NetworkImage(student.avatarUrl),
                          ),
                          InkWell(
                            onTap: changeAvatar,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        student.name,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        student.email,
                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          classRoom?.name ?? 'BELUM DIASSIGN KELAS',
                          style: const TextStyle(
                            color: AppTheme.primaryLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Student Credentials & Roster Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Kependidikan & Pribadi',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Divider(height: 24),
                      _buildProfileRow(Icons.badge_outlined, 'NISN (Nomor Induk)', student.NISN),
                      const Divider(height: 16, thickness: 0.5),
                      _buildProfileRow(Icons.meeting_room_outlined, 'Kelas Terdaftar', classRoom?.name ?? '-'),
                      const Divider(height: 16, thickness: 0.5),
                      _buildProfileRow(Icons.face_outlined, 'Jenis Kelamin', student.gender),
                      const Divider(height: 16, thickness: 0.5),
                      _buildProfileRow(Icons.location_on_outlined, 'Alamat Rumah', student.address),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Colors.grey),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
