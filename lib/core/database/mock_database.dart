// ignore_for_file: non_constant_identifier_names

import 'dart:math';
import '../../shared/domain/models.dart';

class MockDatabase {
  // Singleton Pattern
  static final MockDatabase _instance = MockDatabase._internal();
  factory MockDatabase() => _instance;
  MockDatabase._internal() {
    _initSeedData();
  }

  // Raw mock stores
  final List<Map<String, String>> _credentialsStore = []; // {email, password, userId}
  final List<AppUser> _usersStore = [];
  final List<Student> _studentsStore = [];
  final List<ClassRoom> _classesStore = [];
  final List<Attendance> _attendanceStore = [];
  final List<LessonSchedule> _schedulesStore = [];
  final List<String> _notificationsStore = [];

  void _initSeedData() {
    // 1. Seed Users and Credentials
    // Admin
    _credentialsStore.add({
      'email': 'admin@school.com',
      'password': 'admin123',
      'userId': 'admin_1',
    });
    _usersStore.add(AppUser(
      id: 'admin_1',
      name: 'Dr. John Doe, M.Pd.',
      email: 'admin@school.com',
      role: UserRole.admin,
      avatarUrl: 'https://api.dicebear.com/7.x/adventurer/svg?seed=John',
    ));

    // Students (3 initial)
    final studentData = [
      {
        'id': 'std_1',
        'userId': 'usr_std_1',
        'email': 'student1@school.com',
        'password': 'student123',
        'name': 'Ahmad Fauzi',
        'NISN': '0098716273',
        'gender': 'Laki-laki',
        'address': 'Jl. Merdeka No. 45, Jakarta',
        'seed': 'Ahmad',
      },
      {
        'id': 'std_2',
        'userId': 'usr_std_2',
        'email': 'student2@school.com',
        'password': 'student123',
        'name': 'Sarah Wijaya',
        'NISN': '0098716274',
        'gender': 'Perempuan',
        'address': 'Jl. Mawar Indah Blok C/12, Tangerang',
        'seed': 'Sarah',
      },
      {
        'id': 'std_3',
        'userId': 'usr_std_3',
        'email': 'student3@school.com',
        'password': 'student123',
        'name': 'Budi Santoso',
        'NISN': '0098716275',
        'gender': 'Laki-laki',
        'address': 'Komp. Harapan Baru No. 9, Bekasi',
        'seed': 'Budi',
      },
    ];

    for (var s in studentData) {
      _credentialsStore.add({
        'email': s['email']!,
        'password': s['password']!,
        'userId': s['userId']!,
      });
      _usersStore.add(AppUser(
        id: s['userId']!,
        name: s['name']!,
        email: s['email']!,
        role: UserRole.student,
        avatarUrl: 'https://api.dicebear.com/7.x/adventurer/svg?seed=${s['seed']}',
      ));
      _studentsStore.add(Student(
        id: s['id']!,
        userId: s['userId']!,
        name: s['name']!,
        email: s['email']!,
        NISN: s['NISN']!,
        gender: s['gender']!,
        address: s['address']!,
        avatarUrl: 'https://api.dicebear.com/7.x/adventurer/svg?seed=${s['seed']}',
        classId: null, // assigned below
      ));
    }

    // 2. Seed Classes
    _classesStore.add(ClassRoom(
      id: 'cls_10a',
      name: 'X - IPA 1',
      grade: '10',
      studentIds: [],
    ));
    _classesStore.add(ClassRoom(
      id: 'cls_11b',
      name: 'XI - IPS 2',
      grade: '11',
      studentIds: [],
    ));

    // Assign Ahmad and Sarah to X - IPA 1, Budi to XI - IPS 2
    assignStudentToClass('std_1', 'cls_10a');
    assignStudentToClass('std_2', 'cls_10a');
    assignStudentToClass('std_3', 'cls_11b');

    // 3. Seed Attendance History (for the past 5 school days)
    final statuses = [
      AttendanceStatus.hadir,
      AttendanceStatus.hadir,
      AttendanceStatus.hadir,
      AttendanceStatus.izin,
      AttendanceStatus.sakit
    ];
    final random = Random();
    final today = DateTime.now();

    for (int i = 0; i < 5; i++) {
      final dateStr = _formatDate(today.subtract(Duration(days: i)));
      // don't record on weekend
      final dt = today.subtract(Duration(days: i));
      if (dt.weekday == DateTime.saturday || dt.weekday == DateTime.sunday) {
        continue;
      }
      for (var student in _studentsStore) {
        // Ahmad Fauzi mostly present
        AttendanceStatus status = AttendanceStatus.hadir;
        if (student.id == 'std_2' && i == 1) {
          status = AttendanceStatus.sakit;
        } else if (student.id == 'std_3' && i == 2) {
          status = AttendanceStatus.izin;
        } else if (random.nextDouble() > 0.9) {
          status = statuses[random.nextInt(statuses.length)];
        }

        _attendanceStore.add(Attendance(
          id: 'att_${student.id}_$i',
          studentId: student.id,
          date: dateStr,
          status: status,
          notes: status == AttendanceStatus.hadir ? 'Hadir tepat waktu' : 'Keterangan tercatat',
        ));
      }
    }

    // 4. Seed Lesson Schedules
    // For Class X - IPA 1 (cls_10a)
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final subjectsClassA = [
      {'name': 'Matematika IPA', 'teacher': 'Dr. Rian Hermawan'},
      {'name': 'Fisika', 'teacher': 'Ibu Sri Lestari'},
      {'name': 'Kimia', 'teacher': 'Bapak Joko Susilo'},
      {'name': 'Bahasa Indonesia', 'teacher': 'Ibu Rina Melati'},
      {'name': 'Bahasa Inggris', 'teacher': 'Mr. Alex Smith'},
    ];

    for (int i = 0; i < days.length; i++) {
      _schedulesStore.add(LessonSchedule(
        id: 'sch_10a_1_$i',
        classId: 'cls_10a',
        subjectName: subjectsClassA[i]['name']!,
        teacherName: subjectsClassA[i]['teacher']!,
        dayOfWeek: days[i],
        startTime: '07:30',
        endTime: '09:00',
      ));
      _schedulesStore.add(LessonSchedule(
        id: 'sch_10a_2_$i',
        classId: 'cls_10a',
        subjectName: subjectsClassA[(i + 1) % subjectsClassA.length]['name']!,
        teacherName: subjectsClassA[(i + 1) % subjectsClassA.length]['teacher']!,
        dayOfWeek: days[i],
        startTime: '09:30',
        endTime: '11:00',
      ));
      _schedulesStore.add(LessonSchedule(
        id: 'sch_10a_3_$i',
        classId: 'cls_10a',
        subjectName: 'Pendidikan Jasmani',
        teacherName: 'Bapak Herianto',
        dayOfWeek: 'Friday',
        startTime: '07:30',
        endTime: '09:00',
      ));
    }

    // For Class XI - IPS 2 (cls_11b)
    final subjectsClassB = [
      {'name': 'Sosiologi', 'teacher': 'Ibu Fitriani'},
      {'name': 'Geografi', 'teacher': 'Bapak Bambang'},
      {'name': 'Ekonomi', 'teacher': 'Ibu Kartika'},
      {'name': 'Sejarah', 'teacher': 'Bapak Yusuf'},
      {'name': 'Bahasa Inggris', 'teacher': 'Mr. Alex Smith'},
    ];

    for (int i = 0; i < days.length; i++) {
      _schedulesStore.add(LessonSchedule(
        id: 'sch_11b_1_$i',
        classId: 'cls_11b',
        subjectName: subjectsClassB[i]['name']!,
        teacherName: subjectsClassB[i]['teacher']!,
        dayOfWeek: days[i],
        startTime: '08:00',
        endTime: '09:30',
      ));
      _schedulesStore.add(LessonSchedule(
        id: 'sch_11b_2_$i',
        classId: 'cls_11b',
        subjectName: subjectsClassB[(i + 1) % subjectsClassB.length]['name']!,
        teacherName: subjectsClassB[(i + 1) % subjectsClassB.length]['teacher']!,
        dayOfWeek: days[i],
        startTime: '10:00',
        endTime: '11:30',
      ));
    }

    // Seed school notifications
    _notificationsStore.addAll([
      'Pengumuman: Ujian Akhir Semester (UAS) akan dimulai pada tanggal 10 Juni 2026. Persiapkan diri Anda.',
      'Kegiatan: Kerja bakti sekolah akan diadakan pada hari Jumat ini, harap membawa peralatan kebersihan.',
      'Info: Pendaftaran ekstrakurikuler baru resmi dibuka. Hubungi Pembina OSIS.',
    ]);
  }

  String _formatDate(DateTime dt) {
    String month = dt.month.toString().padLeft(2, '0');
    String day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }

  // --- Auth Operations ---
  Map<String, dynamic>? authenticate(String email, String password) {
    // Find credentials
    final cred = _credentialsStore.firstWhere(
      (c) => c['email'] == email.trim() && c['password'] == password,
      orElse: () => {},
    );

    if (cred.isEmpty) return null;

    final user = _usersStore.firstWhere((u) => u.id == cred['userId']);
    // Generate mock JWT token: jwt_role_userId_timestamp
    final String token = 'jwt_${user.role.name}_${user.id}_${DateTime.now().millisecondsSinceEpoch}';

    return {
      'user': user,
      'token': token,
    };
  }

  AppUser? getUserById(String id) {
    try {
      return _usersStore.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  bool updatePassword(String userId, String oldPassword, String newPassword) {
    try {
      final cred = _credentialsStore.firstWhere((c) => c['userId'] == userId);
      if (cred['password'] == oldPassword) {
        cred['password'] = newPassword;
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  void updateUserProfile(String id, String name, String email) {
    final idx = _usersStore.indexWhere((u) => u.id == id);
    if (idx != -1) {
      final u = _usersStore[idx];
      _usersStore[idx] = AppUser(
        id: u.id,
        name: name,
        email: email,
        role: u.role,
        avatarUrl: u.avatarUrl,
      );

      // update credentials
      final cIdx = _credentialsStore.indexWhere((c) => c['userId'] == id);
      if (cIdx != -1) {
        _credentialsStore[cIdx]['email'] = email;
      }

      // If it's a student, update student object too
      final sIdx = _studentsStore.indexWhere((s) => s.userId == id);
      if (sIdx != -1) {
        _studentsStore[sIdx] = _studentsStore[sIdx].copyWith(
          name: name,
          email: email,
        );
      }
    }
  }

  // --- Student Operations (CRUD) ---
  List<Student> getAllStudents() => List.unmodifiable(_studentsStore);

  Student? getStudentById(String id) {
    try {
      return _studentsStore.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Student? getStudentByUserId(String userId) {
    try {
      return _studentsStore.firstWhere((s) => s.userId == userId);
    } catch (_) {
      return null;
    }
  }

  Student createStudent({
    required String name,
    required String email,
    required String NISN,
    required String gender,
    required String address,
    String? classId,
  }) {
    final id = 'std_${DateTime.now().millisecondsSinceEpoch}';
    final userId = 'usr_std_${DateTime.now().millisecondsSinceEpoch}';
    final seed = name.replaceAll(' ', '');
    final avatarUrl = 'https://api.dicebear.com/7.x/adventurer/svg?seed=$seed';

    // Create user credentials
    _credentialsStore.add({
      'email': email.trim(),
      'password': 'student123', // default password
      'userId': userId,
    });

    // Create AppUser
    final appUser = AppUser(
      id: userId,
      name: name,
      email: email,
      role: UserRole.student,
      avatarUrl: avatarUrl,
    );
    _usersStore.add(appUser);

    // Create Student
    final newStudent = Student(
      id: id,
      userId: userId,
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      NISN: NISN,
      gender: gender,
      address: address,
      classId: null, // assigned below
    );
    _studentsStore.add(newStudent);

    if (classId != null) {
      assignStudentToClass(id, classId);
    }

    return newStudent;
  }

  void updateStudent(Student updated) {
    final index = _studentsStore.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      final old = _studentsStore[index];
      _studentsStore[index] = updated;

      // Sync name/email changes to AppUser
      final uIndex = _usersStore.indexWhere((u) => u.id == old.userId);
      if (uIndex != -1) {
        final user = _usersStore[uIndex];
        _usersStore[uIndex] = AppUser(
          id: user.id,
          name: updated.name,
          email: updated.email,
          role: user.role,
          avatarUrl: updated.avatarUrl.isNotEmpty ? updated.avatarUrl : user.avatarUrl,
        );
      }

      // Sync credentials email
      final cIndex = _credentialsStore.indexWhere((c) => c['userId'] == old.userId);
      if (cIndex != -1) {
        _credentialsStore[cIndex]['email'] = updated.email;
      }

      // Sync classes list
      if (old.classId != updated.classId) {
        if (old.classId != null) {
          unassignStudentFromClass(old.id, old.classId!);
        }
        if (updated.classId != null) {
          assignStudentToClass(updated.id, updated.classId!);
        }
      }
    }
  }

  void deleteStudent(String id) {
    final student = getStudentById(id);
    if (student != null) {
      // Remove from class registry
      if (student.classId != null) {
        unassignStudentFromClass(student.id, student.classId!);
      }
      // Remove attendance
      _attendanceStore.removeWhere((a) => a.studentId == student.id);
      // Remove credentials
      _credentialsStore.removeWhere((c) => c['userId'] == student.userId);
      // Remove AppUser
      _usersStore.removeWhere((u) => u.id == student.userId);
      // Remove Student
      _studentsStore.removeWhere((s) => s.id == id);
    }
  }

  // --- Class Operations (CRUD) ---
  List<ClassRoom> getAllClasses() => List.unmodifiable(_classesStore);

  ClassRoom? getClassById(String id) {
    try {
      return _classesStore.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  ClassRoom createClass(String name, String grade) {
    final id = 'cls_${DateTime.now().millisecondsSinceEpoch}';
    final newClass = ClassRoom(
      id: id,
      name: name,
      grade: grade,
      studentIds: [],
    );
    _classesStore.add(newClass);
    return newClass;
  }

  void updateClass(ClassRoom updated) {
    final index = _classesStore.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _classesStore[index] = updated;
    }
  }

  void deleteClass(String id) {
    final classRoom = getClassById(id);
    if (classRoom != null) {
      // Set student classIds to null
      for (var stdId in classRoom.studentIds) {
        final sIdx = _studentsStore.indexWhere((s) => s.id == stdId);
        if (sIdx != -1) {
          _studentsStore[sIdx] = _studentsStore[sIdx].copyWith(classId: null);
        }
      }
      // Remove schedules
      _schedulesStore.removeWhere((s) => s.classId == id);
      // Remove Class
      _classesStore.removeWhere((c) => c.id == id);
    }
  }

  void assignStudentToClass(String studentId, String classId) {
    // Check student
    final sIdx = _studentsStore.indexWhere((s) => s.id == studentId);
    if (sIdx != -1) {
      final oldClassId = _studentsStore[sIdx].classId;
      if (oldClassId != null && oldClassId != classId) {
        unassignStudentFromClass(studentId, oldClassId);
      }

      _studentsStore[sIdx] = _studentsStore[sIdx].copyWith(classId: classId);

      // Add to class registry
      final cIdx = _classesStore.indexWhere((c) => c.id == classId);
      if (cIdx != -1) {
        final studentIds = List<String>.from(_classesStore[cIdx].studentIds);
        if (!studentIds.contains(studentId)) {
          studentIds.add(studentId);
          _classesStore[cIdx] = _classesStore[cIdx].copyWith(studentIds: studentIds);
        }
      }
    }
  }

  void unassignStudentFromClass(String studentId, String classId) {
    final sIdx = _studentsStore.indexWhere((s) => s.id == studentId);
    if (sIdx != -1 && _studentsStore[sIdx].classId == classId) {
      _studentsStore[sIdx] = _studentsStore[sIdx].copyWith(classId: null);
    }

    final cIdx = _classesStore.indexWhere((c) => c.id == classId);
    if (cIdx != -1) {
      final studentIds = List<String>.from(_classesStore[cIdx].studentIds);
      studentIds.remove(studentId);
      _classesStore[cIdx] = _classesStore[cIdx].copyWith(studentIds: studentIds);
    }
  }

  // --- Attendance Operations ---
  List<Attendance> getAllAttendance() => List.unmodifiable(_attendanceStore);

  List<Attendance> getAttendanceByStudent(String studentId) {
    return _attendanceStore.where((a) => a.studentId == studentId).toList();
  }

  List<Attendance> getAttendanceByDateAndClass(String date, String classId) {
    final classRoom = getClassById(classId);
    if (classRoom == null) return [];
    return _attendanceStore
        .where((a) => a.date == date && classRoom.studentIds.contains(a.studentId))
        .toList();
  }

  void saveAttendance({
    required String studentId,
    required String date,
    required AttendanceStatus status,
    required String notes,
  }) {
    // Find existing
    final idx = _attendanceStore.indexWhere((a) => a.studentId == studentId && a.date == date);
    if (idx != -1) {
      _attendanceStore[idx] = Attendance(
        id: _attendanceStore[idx].id,
        studentId: studentId,
        date: date,
        status: status,
        notes: notes,
      );
    } else {
      _attendanceStore.add(Attendance(
        id: 'att_${studentId}_${DateTime.now().millisecondsSinceEpoch}',
        studentId: studentId,
        date: date,
        status: status,
        notes: notes,
      ));
    }
  }

  // --- Schedule Operations ---
  List<LessonSchedule> getSchedulesByClass(String classId) {
    return _schedulesStore.where((s) => s.classId == classId).toList();
  }

  // --- Notifications ---
  List<String> getNotifications() => List.unmodifiable(_notificationsStore);
  void addNotification(String msg) {
    _notificationsStore.insert(0, msg);
  }
}
