import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';

class AdminAttendanceScreen extends ConsumerStatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  ConsumerState<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends ConsumerState<AdminAttendanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Input State
  String? _selectedClassId;
  DateTime _selectedDate = DateTime.now();
  final Map<String, AttendanceStatus> _tempStatusMap = {};
  final Map<String, TextEditingController> _notesControllers = {};

  // History State
  String? _historyClassId;
  DateTime _historyDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    String month = dt.month.toString().padLeft(2, '0');
    String day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }

  void _loadExistingAttendance(List<Attendance> allAttendance, List<Student> students) {
    if (_selectedClassId == null) return;
    
    final dateStr = _formatDate(_selectedDate);
    for (var student in students) {
      if (student.classId == _selectedClassId) {
        // Find existing record
        final match = allAttendance.firstWhere(
          (a) => a.studentId == student.id && a.date == dateStr,
          orElse: () => Attendance(id: '', studentId: '', date: '', status: AttendanceStatus.hadir, notes: ''),
        );
        
        _tempStatusMap[student.id] = match.id.isNotEmpty ? match.status : AttendanceStatus.hadir;
        if (!_notesControllers.containsKey(student.id)) {
          _notesControllers[student.id] = TextEditingController(text: match.notes);
        } else {
          _notesControllers[student.id]!.text = match.notes;
        }
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isHistory) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isHistory ? _historyDate : _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppTheme.primaryLight,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isHistory) {
          _historyDate = picked;
        } else {
          _selectedDate = picked;
        }
      });
    }
  }

  void _saveAllAttendance() {
    if (_selectedClassId == null) return;
    
    final dateStr = _formatDate(_selectedDate);
    _tempStatusMap.forEach((studentId, status) {
      final notes = _notesControllers[studentId]?.text ?? 'Tercatat oleh admin';
      ref.read(attendanceProvider.notifier).saveAttendance(
            studentId: studentId,
            date: dateStr,
            status: status,
            notes: notes.isEmpty ? 'Hadir' : notes,
          );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Absensi tanggal $dateStr berhasil disimpan!'),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(classesProvider);
    final students = ref.watch(studentsProvider);
    final attendance = ref.watch(attendanceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Load temp values if class selection changes
    if (_selectedClassId != null && _tempStatusMap.isEmpty) {
      _loadExistingAttendance(attendance, students);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          'Kelola Absensi',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
        ),
        const SizedBox(height: 12),
        
        // Custom TabBar
        TabBar(
          controller: _tabController,
          labelColor: isDark ? Colors.white : AppTheme.primaryLight,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primaryLight,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Input Kehadiran'),
            Tab(text: 'Riwayat Kehadiran'),
          ],
        ),
        const SizedBox(height: 24),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // PANEL 1: INPUT ABSENSI
              _buildInputPanel(classes, students, attendance, isDark),

              // PANEL 2: RIWAYAT ABSENSI
              _buildHistoryPanel(classes, students, attendance, isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputPanel(List<ClassRoom> classes, List<Student> students, List<Attendance> allAttendance, bool isDark) {
    final selectedClass = _selectedClassId != null ? classes.firstWhere((c) => c.id == _selectedClassId, orElse: () => classes.first) : null;
    final classStudents = selectedClass != null ? students.where((s) => s.classId == selectedClass.id).toList() : [];

    return Column(
      children: [
        // Filtering Bar
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedClassId,
                hint: const Text('Pilih Kelas...'),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                ),
                items: classes.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedClassId = val;
                    _tempStatusMap.clear(); // trigger reload
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: () => _selectDate(context, false),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 20, color: AppTheme.primaryLight),
                    const SizedBox(width: 10),
                    Text(
                      _formatDate(_selectedDate),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Students List
        Expanded(
          child: _selectedClassId == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.checklist_rounded, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        'Silakan pilih kelas untuk memulai absensi',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : classStudents.isEmpty
                  ? const Center(child: Text('Tidak ada murid terdaftar di kelas ini.'))
                  : ListView.builder(
                      itemCount: classStudents.length,
                      itemBuilder: (context, index) {
                        final student = classStudents[index];
                        final status = _tempStatusMap[student.id] ?? AttendanceStatus.hadir;
                        final noteController = _notesControllers[student.id];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundImage: NetworkImage(student.avatarUrl),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('NISN: ${student.NISN}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      const SizedBox(height: 6),
                                      // Note text field
                                      SizedBox(
                                        height: 36,
                                        child: TextFormField(
                                          controller: noteController,
                                          style: const TextStyle(fontSize: 12),
                                          decoration: InputDecoration(
                                            hintText: 'Catatan tambahan...',
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                            filled: true,
                                            fillColor: isDark ? Colors.black26 : Colors.grey[100],
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Colored capsules selection
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: AttendanceStatus.values.map((s) {
                                    final isSelected = status == s;
                                    Color btnColor;
                                    String label;
                                    switch (s) {
                                      case AttendanceStatus.hadir:
                                        btnColor = Colors.teal;
                                        label = 'H';
                                        break;
                                      case AttendanceStatus.sakit:
                                        btnColor = Colors.amber;
                                        label = 'S';
                                        break;
                                      case AttendanceStatus.izin:
                                        btnColor = Colors.blue;
                                        label = 'I';
                                        break;
                                      case AttendanceStatus.alfa:
                                        btnColor = Colors.redAccent;
                                        label = 'A';
                                        break;
                                    }

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 3.0),
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _tempStatusMap[student.id] = s;
                                          });
                                        },
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isSelected ? btnColor : Colors.transparent,
                                            border: Border.all(color: btnColor, width: 1.5),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : btnColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),

        if (_selectedClassId != null && classStudents.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ElevatedButton(
              onPressed: _saveAllAttendance,
              child: const Text('Simpan Absensi Hari Ini', style: TextStyle(color: Colors.white)),
            ),
          ),
      ],
    );
  }

  Widget _buildHistoryPanel(List<ClassRoom> classes, List<Student> students, List<Attendance> allAttendance, bool isDark) {
    final selectedClass = _historyClassId != null ? classes.firstWhere((c) => c.id == _historyClassId, orElse: () => classes.first) : null;
    final classStudents = selectedClass != null ? students.where((s) => s.classId == selectedClass.id).toList() : [];
    
    final dateStr = _formatDate(_historyDate);
    final dayAttendance = selectedClass != null
        ? allAttendance.where((a) => a.date == dateStr && classStudents.map((s) => s.id).contains(a.studentId)).toList()
        : [];

    return Column(
      children: [
        // Filter Bar
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _historyClassId,
                hint: const Text('Pilih Kelas...'),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                ),
                items: classes.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (val) {
                  setState(() {
                    _historyClassId = val;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: () => _selectDate(context, true),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 20, color: AppTheme.primaryLight),
                    const SizedBox(width: 10),
                    Text(
                      dateStr,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Roster History List
        Expanded(
          child: _historyClassId == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        'Silakan pilih kelas untuk memuat riwayat absensi',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : dayAttendance.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_busy_rounded, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Absensi belum dicatat pada tanggal $dateStr',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: dayAttendance.length,
                      itemBuilder: (context, index) {
                        final record = dayAttendance[index];
                        final student = students.firstWhere((s) => s.id == record.studentId);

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
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundImage: NetworkImage(student.avatarUrl),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('Keterangan: ${record.notes}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    record.status.name.toUpperCase(),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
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
}
