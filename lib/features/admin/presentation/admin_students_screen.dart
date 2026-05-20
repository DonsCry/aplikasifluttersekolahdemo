import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';

class AdminStudentsScreen extends ConsumerStatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  ConsumerState<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends ConsumerState<AdminStudentsScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditStudentDialog({Student? student}) {
    final isEdit = student != null;
    final formKey = GlobalKey<FormState>();
    
    final nameController = TextEditingController(text: student?.name);
    final emailController = TextEditingController(text: student?.email);
    final nisnController = TextEditingController(text: student?.NISN);
    final addressController = TextEditingController(text: student?.address);
    String gender = student?.gender ?? 'Laki-laki';
    String? selectedClassId = student?.classId;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final classes = ref.watch(classesProvider);

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                isEdit ? 'Ubah Informasi Murid' : 'Tambah Murid Baru',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: nameController,
                          validator: (val) => Validators.validateRequired(val, 'Nama Lengkap'),
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: emailController,
                          validator: Validators.validateEmail,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: nisnController,
                          validator: (val) => Validators.validateRequired(val, 'NISN'),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'NISN (Nomor Induk)',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Gender Selector
                        Text('Jenis Kelamin', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        StatefulBuilder(
                          builder: (context, setState) => Row(
                            children: [
                              Expanded(
                                child: RadioListTile<String>(
                                  title: const Text('Laki-laki', style: TextStyle(fontSize: 14)),
                                  value: 'Laki-laki',
                                  groupValue: gender,
                                  onChanged: (val) {
                                    if (val != null) setState(() => gender = val);
                                  },
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<String>(
                                  title: const Text('Perempuan', style: TextStyle(fontSize: 14)),
                                  value: 'Perempuan',
                                  groupValue: gender,
                                  onChanged: (val) {
                                    if (val != null) setState(() => gender = val);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Class Assignment
                        Text('Penempatan Kelas (Opsional)', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        StatefulBuilder(
                          builder: (context, setState) => DropdownButtonFormField<String>(
                            value: selectedClassId,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.meeting_room_outlined),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('Belum Diassign Kelas'),
                              ),
                              ...classes.map((cls) => DropdownMenuItem<String>(
                                    value: cls.id,
                                    child: Text(cls.name),
                                  )),
                            ],
                            onChanged: (val) {
                              setState(() => selectedClassId = val);
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: addressController,
                          validator: (val) => Validators.validateRequired(val, 'Alamat'),
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Rumah',
                            prefixIcon: Icon(Icons.home_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      if (isEdit) {
                        final updated = student.copyWith(
                          name: nameController.text,
                          email: emailController.text,
                          NISN: nisnController.text,
                          gender: gender,
                          address: addressController.text,
                          classId: selectedClassId,
                        );
                        ref.read(studentsProvider.notifier).updateStudent(updated);
                        if (selectedClassId != null) {
                          ref.read(classesProvider.notifier).assignStudentToClass(student.id, selectedClassId!);
                        } else if (student.classId != null) {
                          ref.read(classesProvider.notifier).unassignStudentFromClass(student.id, student.classId!);
                        }
                      } else {
                        ref.read(studentsProvider.notifier).addStudent(
                              name: nameController.text,
                              email: emailController.text,
                              NISN: nisnController.text,
                              gender: gender,
                              address: addressController.text,
                              classId: selectedClassId,
                            );
                      }
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEdit ? 'Data murid diperbarui' : 'Murid baru ditambahkan'),
                          backgroundColor: Colors.teal,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryLight,
                    minimumSize: const Size(100, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(isEdit ? 'Simpan' : 'Tambah', style: const TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmDialog(Student student) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Hapus Murid'),
          content: Text('Apakah Anda yakin ingin menghapus data murid "${student.name}"? Semua riwayat kehadiran akan dihapus.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(studentsProvider.notifier).deleteStudent(student.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Murid "${student.name}" telah dihapus'),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showStudentDetail(Student student, ClassRoom? studentClass) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundImage: NetworkImage(student.avatarUrl),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        Text(
                          student.email,
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryLight.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            studentClass?.name ?? 'BELUM ADA KELAS',
                            style: const TextStyle(color: AppTheme.secondaryLight, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text('Data Diri Lengkap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Divider(height: 20),
              _buildDetailRow(Icons.badge_outlined, 'NISN (Nomor Induk)', student.NISN),
              _buildDetailRow(Icons.face_outlined, 'Jenis Kelamin', student.gender),
              _buildDetailRow(Icons.location_on_outlined, 'Alamat Rumah', student.address),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit Profil'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showAddEditStudentDialog(student: student);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.delete_forever_rounded, size: 18, color: Colors.white),
                      label: const Text('Hapus Murid', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showDeleteConfirmDialog(student);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = ref.watch(studentsProvider);
    final classes = ref.watch(classesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredStudents = students.where((s) {
      final nameMatch = s.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final nisnMatch = s.NISN.contains(_searchQuery);
      return nameMatch || nisnMatch;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manajemen Murid',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                ),
                Text(
                  'Kelola dan pantau daftar murid terdaftar',
                  style: TextStyle(color: isDark ? AppTheme.textDarkSecondary : AppTheme.textLightSecondary),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddEditStudentDialog(),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Tambah Murid', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryLight,
                minimumSize: const Size(150, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Search Bar
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari berdasarkan nama murid atau NISN...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                : null,
          ),
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
          },
        ),
        const SizedBox(height: 18),

        // Table / Grid of Students
        Expanded(
          child: filteredStudents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Tidak ada murid ditemukan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = filteredStudents[index];
                    final studentClass = classes.firstWhere(
                      (c) => c.id == student.classId,
                      orElse: () => ClassRoom(id: '', name: 'Belum Diassign', grade: '', studentIds: []),
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showStudentDetail(student, student.classId == null ? null : studentClass),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundImage: NetworkImage(student.avatarUrl),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          'NISN: ${student.NISN}',
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: student.classId == null
                                                ? Colors.grey.withOpacity(0.15)
                                                : AppTheme.secondaryLight.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            studentClass.name,
                                            style: TextStyle(
                                              color: student.classId == null ? Colors.grey[700] : AppTheme.secondaryLight,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: Colors.teal),
                                onPressed: () => _showAddEditStudentDialog(student: student),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_rounded, color: Colors.redAccent),
                                onPressed: () => _showDeleteConfirmDialog(student),
                              ),
                            ],
                          ),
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
