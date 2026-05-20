import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';
import '../../../core/database/mock_database.dart';
import '../../auth/presentation/auth_providers.dart';

class StudentScheduleScreen extends ConsumerStatefulWidget {
  const StudentScheduleScreen({super.key});

  @override
  ConsumerState<StudentScheduleScreen> createState() => _StudentScheduleScreenState();
}

class _StudentScheduleScreenState extends ConsumerState<StudentScheduleScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  final List<String> _daysIndonesian = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];

  @override
  void initState() {
    super.initState();
    // Default select today if it's weekday, else Monday
    int initialIndex = DateTime.now().weekday - 1;
    if (initialIndex > 4) initialIndex = 0; // Saturday/Sunday defaults to Monday
    _tabController = TabController(length: 5, vsync: this, initialIndex: initialIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final students = ref.watch(studentsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final user = authState.user;
    if (user == null) return const SizedBox();

    final student = students.firstWhere(
      (s) => s.userId == user.id,
      orElse: () => Student(id: '', userId: user.id, name: user.name, email: user.email, avatarUrl: user.avatarUrl, NISN: '', gender: '', address: ''),
    );

    final schedules = student.classId != null
        ? MockDatabase().getSchedulesByClass(student.classId!)
        : <LessonSchedule>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Custom Header description
        Text(
          'Jadwal Pelajaran',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Daftar mata pelajaran aktif sesuai pembagian kelas Anda',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),

        // Tabbar Days Selector
        TabBar(
          controller: _tabController,
          labelColor: isDark ? Colors.white : AppTheme.primaryLight,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primaryLight,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: _daysIndonesian.map((day) => Tab(text: day)).toList(),
        ),
        const SizedBox(height: 20),

        // Tab views lists
        Expanded(
          child: student.classId == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      const Text(
                        'Anda belum diassign ke kelas mana pun.\nJadwal tidak tersedia.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: _days.map((day) {
                    final daySchedules = schedules.where((s) => s.dayOfWeek.toLowerCase() == day.toLowerCase()).toList();
                    // Sort by start time
                    daySchedules.sort((a, b) => a.startTime.compareTo(b.startTime));

                    if (daySchedules.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.weekend_rounded, size: 48, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            const Text('Tidak ada jadwal pelajaran hari ini', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: daySchedules.length,
                      itemBuilder: (context, index) {
                        final sch = daySchedules[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryLight.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.menu_book_rounded,
                                    color: AppTheme.primaryLight,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sch.subjectName,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.person_outline_rounded, size: 14, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              sch.teacherName,
                                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      sch.startTime,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppTheme.primaryLight,
                                      ),
                                    ),
                                    Text(
                                      's/d ${sch.endTime}',
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
