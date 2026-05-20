import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/presentation/shared_providers.dart';

class AdminClassesScreen extends ConsumerStatefulWidget {
  const AdminClassesScreen({super.key});

  @override
  ConsumerState<AdminClassesScreen> createState() => _AdminClassesScreenState();
}

class _AdminClassesScreenState extends ConsumerState<AdminClassesScreen> {
  void _showAddEditClassDialog({ClassRoom? classroom}) {
    final isEdit = classroom != null;
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: classroom?.name);
    String grade = classroom?.grade ?? '10';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(isEdit ? 'Ubah Informasi Kelas' : 'Tambah Kelas Baru', style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: nameController,
                  validator: (val) => Validators.validateRequired(val, 'Nama Kelas'),
                  decoration: const InputDecoration(
                    labelText: 'Nama Kelas',
                    hintText: 'X - IPA 1, XI - IPS 2, dll.',
                    prefixIcon: Icon(Icons.meeting_room_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: grade,
                  decoration: const InputDecoration(
                    labelText: 'Tingkatan Kelas',
                    prefixIcon: Icon(Icons.grade_outlined),
                  ),
                  items: ['10', '11', '12'].map((g) => DropdownMenuItem(value: g, child: Text('Kelas $g'))).toList(),
                  onChanged: (val) {
                    if (val != null) grade = val;
                  },
                ),
              ],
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
                    final updated = classroom.copyWith(
                      name: nameController.text,
                      grade: grade,
                    );
                    ref.read(classesProvider.notifier).updateClass(updated);
                  } else {
                    ref.read(classesProvider.notifier).addClass(nameController.text, grade);
                  }
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit ? 'Informasi kelas diperbarui' : 'Kelas baru ditambahkan'),
                      backgroundColor: Colors.teal,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryLight,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isEdit ? 'Simpan' : 'Tambah', style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteClassConfirmDialog(ClassRoom classroom) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Hapus Kelas'),
          content: Text('Apakah Anda yakin ingin menghapus kelas "${classroom.name}"? Siswa di kelas ini akan dialihkan ke status "Belum Diassign Kelas".'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(classesProvider.notifier).deleteClass(classroom.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Kelas "${classroom.name}" telah dihapus'),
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

  void _showManageRosterDialog(ClassRoom classroom) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Consumer(
              builder: (context, ref, _) {
                final allStudents = ref.watch(studentsProvider);
                final classes = ref.watch(classesProvider);
                final currentClass = classes.firstWhere((c) => c.id == classroom.id, orElse: () => classroom);

                return AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kelola Roster: ${currentClass.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Text('Pilih murid yang tergabung dalam kelas ini', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  content: SizedBox(
                    width: 500,
                    height: 400,
                    child: allStudents.isEmpty
                        ? const Center(child: Text('Tidak ada murid terdaftar'))
                        : ListView.builder(
                            itemCount: allStudents.length,
                            itemBuilder: (context, index) {
                              final student = allStudents[index];
                              final isAssignedToThis = currentClass.studentIds.contains(student.id);
                              
                              String subtitle = 'Belum diassign kelas';
                              if (student.classId != null && !isAssignedToThis) {
                                final assignedClass = classes.firstWhere(
                                  (c) => c.id == student.classId,
                                  orElse: () => ClassRoom(id: '', name: '', grade: '', studentIds: []),
                                );
                                subtitle = 'Terdaftar di kelas ${assignedClass.name}';
                              }

                              return CheckboxListTile(
                                secondary: CircleAvatar(
                                  radius: 18,
                                  backgroundImage: NetworkImage(student.avatarUrl),
                                ),
                                title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
                                value: isAssignedToThis,
                                controlAffinity: ListTileControlAffinity.trailing,
                                onChanged: (isChecked) {
                                  if (isChecked == true) {
                                    ref.read(classesProvider.notifier).assignStudentToClass(student.id, currentClass.id);
                                  } else {
                                    ref.read(classesProvider.notifier).unassignStudentFromClass(student.id, currentClass.id);
                                  }
                                  setState(() {});
                                },
                              );
                            },
                          ),
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryLight,
                        minimumSize: const Size(100, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Selesai', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(classesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 800;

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
                  'Manajemen Kelas',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                ),
                Text(
                  'Kelola data rombongan belajar dan pembagian kelas murid',
                  style: TextStyle(color: isDark ? AppTheme.textDarkSecondary : AppTheme.textLightSecondary),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddEditClassDialog(),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Tambah Kelas', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryLight,
                minimumSize: const Size(150, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Grid of Classes
        Expanded(
          child: classes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.meeting_room_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada kelas terdaftar',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isWide ? 1.4 : 1.6,
                  ),
                  itemCount: classes.length,
                  itemBuilder: (context, index) {
                    final cls = classes[index];
                    final studentCount = cls.studentIds.length;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryLight.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Kelas ${cls.grade}',
                                    style: const TextStyle(
                                      color: AppTheme.primaryLight,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_rounded, size: 20, color: Colors.teal),
                                      onPressed: () => _showAddEditClassDialog(classroom: cls),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                                      onPressed: () => _showDeleteClassConfirmDialog(cls),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cls.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$studentCount Murid Terdaftar',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.group_add_rounded, size: 18),
                                label: const Text('Kelola Roster Murid'),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => _showManageRosterDialog(cls),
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
