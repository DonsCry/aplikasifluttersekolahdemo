import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';
import '../../auth/presentation/auth_providers.dart';

class StudentAttendanceScreen extends ConsumerWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final students = ref.watch(studentsProvider);
    final attendance = ref.watch(attendanceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final user = authState.user;
    if (user == null) return const SizedBox();

    // Find student
    final student = students.firstWhere(
      (s) => s.userId == user.id,
      orElse: () => Student(id: '', userId: user.id, name: user.name, email: user.email, avatarUrl: user.avatarUrl, NISN: '', gender: '', address: ''),
    );

    // Get attendance records
    final records = attendance.where((a) => a.studentId == student.id).toList();
    records.sort((a, b) => b.date.compareTo(a.date)); // descending date

    // Calculate metrics
    final total = records.length;
    final present = records.where((r) => r.status == AttendanceStatus.hadir).length;
    final sakit = records.where((r) => r.status == AttendanceStatus.sakit).length;
    final izin = records.where((r) => r.status == AttendanceStatus.izin).length;
    final alfa = records.where((r) => r.status == AttendanceStatus.alfa).length;

    final attendancePercentage = total > 0 ? (present / total) * 100 : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Attendance Ratio Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rasio Kehadiran Kelas',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Berdasarkan $total hari sekolah tercatat',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: attendancePercentage / 100,
                          minHeight: 8,
                          backgroundColor: isDark ? Colors.white12 : const Color(0xFFF1F5F9),
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Text(
                  '${attendancePercentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Quick Stats Blocks
        Row(
          children: [
            Expanded(child: _buildMetricMiniCard('Hadir', present, Colors.teal)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricMiniCard('Sakit', sakit, Colors.amber)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricMiniCard('Izin', izin, Colors.blue)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricMiniCard('Alfa', alfa, Colors.redAccent)),
          ],
        ),
        const SizedBox(height: 24),

        // Timeline History Section
        const Text(
          'Log Kehadiran Saya',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_note_rounded, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      const Text('Belum ada riwayat absensi tercatat', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    Color statusColor = Colors.teal;
                    switch (record.status) {
                      case AttendanceStatus.hadir:
                        statusColor = Colors.teal;
                        break;
                      case AttendanceStatus.sakit:
                        statusColor = Colors.amber;
                        break;
                      case AttendanceStatus.izin:
                        statusColor = Colors.blue;
                        break;
                      case AttendanceStatus.alfa:
                        statusColor = Colors.redAccent;
                        break;
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                record.status == AttendanceStatus.hadir
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.info_outline_rounded,
                                color: statusColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.date,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  Text(
                                    record.notes,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                record.status.name.toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMetricMiniCard(String label, int value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        child: Column(
          children: [
            Text(
              value.toString(),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
