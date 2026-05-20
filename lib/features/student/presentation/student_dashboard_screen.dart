import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';
import '../../../core/database/mock_database.dart';
import '../../auth/presentation/auth_providers.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final students = ref.watch(studentsProvider);
    final classes = ref.watch(classesProvider);
    final attendance = ref.watch(attendanceProvider);
    final notifications = ref.watch(notificationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 800;

    final user = authState.user;
    if (user == null) return const SizedBox();

    // Find student details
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

    // Find class room
    final classRoom = student.classId != null
        ? classes.firstWhere((c) => c.id == student.classId, orElse: () => ClassRoom(id: '', name: 'Tanpa Kelas', grade: '', studentIds: []))
        : null;

    // Calculate attendance statistics
    final studentAttendance = attendance.where((a) => a.studentId == student.id).toList();
    final totalDays = studentAttendance.length;
    final presentDays = studentAttendance.where((a) => a.status == AttendanceStatus.hadir).length;
    final attendancePercentage = totalDays > 0 ? (presentDays / totalDays) * 100 : 0.0;

    // Load schedule for student's class
    final schedules = student.classId != null ? MockDatabase().getSchedulesByClass(student.classId!) : <LessonSchedule>[];
    
    // Get schedule for today (e.g. Wednesday -> Wednesday)
    final daysEnglish = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final weekdayName = daysEnglish[DateTime.now().weekday - 1];
    final todaySchedules = schedules.where((s) => s.dayOfWeek.toLowerCase() == weekdayName.toLowerCase()).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTheme.softShadow(isDark),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  Positioned(
                    right: -30,
                    bottom: -30,
                    child: Opacity(
                      opacity: 0.1,
                      child: Icon(Icons.school_rounded, size: 180, color: Colors.white),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white24,
                          backgroundImage: NetworkImage(student.avatarUrl),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, ${student.name}!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                classRoom != null ? 'Siswa Terdaftar - ${classRoom.name}' : 'Belum Terdaftar di Kelas',
                                style: const TextStyle(
                                  color: Color(0xDDFFFFFF),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NISN: ${student.NISN}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Two Panels: Stats & Today's schedule
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: _buildAttendanceStatsCard(context, attendancePercentage, totalDays, presentDays, isDark),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: _buildTodayScheduleCard(context, todaySchedules, isDark),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _buildAttendanceStatsCard(context, attendancePercentage, totalDays, presentDays, isDark),
                    const SizedBox(height: 16),
                    _buildTodayScheduleCard(context, todaySchedules, isDark),
                  ],
                ),
          const SizedBox(height: 24),

          // Announcement Section
          _buildAnnouncementsCard(context, notifications, isDark),
        ],
      ),
    );
  }

  Widget _buildAttendanceStatsCard(BuildContext context, double percentage, int total, int present, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Kehadiran Saya',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
            ),
            const SizedBox(height: 24),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 10,
                    backgroundColor: isDark ? Colors.white12 : const Color(0xFFF1F5F9),
                    color: AppTheme.secondaryLight,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
                    ),
                    const Text(
                      'Rasio Hadir',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatColumn('Total Hari', total.toString()),
                Container(height: 20, width: 1, color: Colors.grey[300]),
                _buildStatColumn('Hadir', present.toString()),
                Container(height: 20, width: 1, color: Colors.grey[300]),
                _buildStatColumn('Absen', (total - present).toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildTodayScheduleCard(BuildContext context, List<LessonSchedule> todaySchedules, bool isDark) {
    return Card(
      child: Container(
        height: 250,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pelajaran Hari Ini',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                ),
                const Icon(Icons.menu_book_rounded, color: AppTheme.primaryLight, size: 20),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: todaySchedules.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.weekend_rounded, size: 40, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          const Text('Tidak ada kelas dijadwalkan hari ini', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: todaySchedules.length,
                      itemBuilder: (context, index) {
                        final sch = todaySchedules[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryLight.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.timer_outlined, color: AppTheme.primaryLight, size: 18),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(sch.subjectName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    Text('Guru: ${sch.teacherName}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              Text(
                                '${sch.startTime} - ${sch.endTime}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryLight),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementsCard(BuildContext context, List<String> notifications, bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.campaign_outlined, color: Colors.amber, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Pengumuman Sekolah',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 32),
            notifications.isEmpty
                ? const Text('Belum ada pengumuman baru dari sekolah.', style: TextStyle(color: Colors.grey))
                : Column(
                    children: notifications.map((note) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.amber,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                note,
                                style: const TextStyle(fontSize: 14, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    ));
  }
}
