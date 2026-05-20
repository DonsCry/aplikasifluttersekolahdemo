import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final students = ref.watch(studentsProvider);
    final classes = ref.watch(classesProvider);
    final attendance = ref.watch(attendanceProvider);
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 800;

    // Calculate stats
    final totalStudents = students.length;
    final totalClasses = classes.length;
    
    // Get unique dates in attendance database to find latest recorded day
    final dates = attendance.map((a) => a.date).toSet().toList();
    dates.sort((a, b) => b.compareTo(a)); // Sort desc (latest first)
    
    double todayPresenceRate = 0.0;
    String activeDate = 'Tidak ada data';
    if (dates.isNotEmpty) {
      activeDate = dates[0];
      final dayRecords = attendance.where((a) => a.date == activeDate).toList();
      if (dayRecords.isNotEmpty) {
        final presentCount = dayRecords.where((r) => r.status == AttendanceStatus.hadir).length;
        todayPresenceRate = (presentCount / dayRecords.length) * 100;
      }
    }

    // Prepare chart data (last 5 records)
    final chartDates = dates.take(5).toList().reversed.toList();
    final List<FlSpot> spots = [];
    for (int i = 0; i < chartDates.length; i++) {
      final date = chartDates[i];
      final records = attendance.where((a) => a.date == date).toList();
      if (records.isNotEmpty) {
        final present = records.where((r) => r.status == AttendanceStatus.hadir).length;
        final percentage = (present / records.length) * 100;
        spots.add(FlSpot(i.toDouble(), percentage));
      }
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting & Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Akademik',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Status sekolah untuk tanggal $activeDate',
                    style: TextStyle(
                      color: isDark ? AppTheme.textDarkSecondary : AppTheme.textLightSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Summary Cards Grid
          isWide
              ? Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Total Murid',
                        value: totalStudents.toString(),
                        subtitle: 'Terdaftar aktif',
                        icon: Icons.people_rounded,
                        gradient: AppTheme.primaryGradient,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Total Kelas',
                        value: totalClasses.toString(),
                        subtitle: 'Rombongan belajar',
                        icon: Icons.class_rounded,
                        gradient: AppTheme.secondaryGradient,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Kehadiran Hari Ini',
                        value: '${todayPresenceRate.toStringAsFixed(1)}%',
                        subtitle: 'Persentase hadir',
                        icon: Icons.done_all_rounded,
                        gradient: AppTheme.accentGradient,
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _buildSummaryCard(
                      context,
                      title: 'Total Murid',
                      value: totalStudents.toString(),
                      subtitle: 'Terdaftar aktif',
                      icon: Icons.people_rounded,
                      gradient: AppTheme.primaryGradient,
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryCard(
                      context,
                      title: 'Total Kelas',
                      value: totalClasses.toString(),
                      subtitle: 'Rombongan belajar',
                      icon: Icons.class_rounded,
                      gradient: AppTheme.secondaryGradient,
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryCard(
                      context,
                      title: 'Kehadiran Hari Ini',
                      value: '${todayPresenceRate.toStringAsFixed(1)}%',
                      subtitle: 'Persentase hadir',
                      icon: Icons.done_all_rounded,
                      gradient: AppTheme.accentGradient,
                    ),
                  ],
                ),
          const SizedBox(height: 24),

          // Chart Section & Activity Section
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildChartCard(context, spots, chartDates),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: _buildActivityCard(context, attendance, students),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _buildChartCard(context, spots, chartDates),
                    const SizedBox(height: 16),
                    _buildActivityCard(context, attendance, students),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? AppTheme.cardDark : Colors.white,
        boxShadow: AppTheme.softShadow(isDark),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFE2E8F0),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background blur shape
            Positioned(
              right: -20,
              bottom: -20,
              child: Opacity(
                opacity: 0.05,
                child: Icon(icon, size: 120),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.textDarkSecondary : AppTheme.textLightSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppTheme.textLightPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppTheme.textDarkSecondary.withOpacity(0.8) : AppTheme.textLightSecondary.withOpacity(0.8),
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
    );
  }

  Widget _buildChartCard(BuildContext context, List<FlSpot> spots, List<String> chartDates) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      height: 380,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadow(isDark),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFE2E8F0),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tren Kehadiran Murid',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Persentase kehadiran harian 5 hari terakhir',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: spots.isEmpty
                ? const Center(child: Text('Data tidak cukup untuk grafik'))
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: isDark ? Colors.white10 : Colors.black12,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 20,
                            getTitlesWidget: (val, meta) => Text(
                              '${val.toInt()}%',
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                            reservedSize: 36,
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              int index = val.toInt();
                              if (index >= 0 && index < chartDates.length) {
                                // Shorten YYYY-MM-DD to MM-DD
                                final parts = chartDates[index].split('-');
                                if (parts.length >= 3) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      '${parts[2]}/${parts[1]}',
                                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                                    ),
                                  );
                                }
                              }
                              return const SizedBox();
                            },
                            reservedSize: 24,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: spots.length - 1.0,
                      minY: 0,
                      maxY: 100,
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryLight, AppTheme.secondaryLight],
                          ),
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.primaryLight.withOpacity(0.2),
                                AppTheme.secondaryLight.withOpacity(0.01),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(BuildContext context, List<Attendance> attendance, List<Student> students) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Get latest 4 attendance entries
    final sortedAttendance = List<Attendance>.from(attendance);
    sortedAttendance.sort((a, b) => b.id.compareTo(a.id));
    final recent = sortedAttendance.take(4).toList();

    return Container(
      height: 380,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadow(isDark),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFE2E8F0),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aktivitas Terbaru',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Catatan absensi murid terbaru',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: recent.isEmpty
                ? const Center(child: Text('Belum ada aktivitas'))
                : ListView.builder(
                    itemCount: recent.length,
                    itemBuilder: (context, index) {
                      final record = recent[index];
                      // Find student
                      final student = students.firstWhere(
                        (s) => s.id == record.studentId,
                        orElse: () => Student(
                          id: '',
                          userId: '',
                          name: 'Unknown Student',
                          email: '',
                          avatarUrl: '',
                          NISN: '',
                          gender: '',
                          address: '',
                        ),
                      );

                      Color statusColor;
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

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: student.avatarUrl.isNotEmpty ? NetworkImage(student.avatarUrl) : null,
                              child: student.avatarUrl.isEmpty ? const Icon(Icons.person) : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  Text(
                                    '${record.date} • ${record.notes}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
