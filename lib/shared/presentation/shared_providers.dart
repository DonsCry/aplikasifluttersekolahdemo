// ignore_for_file: non_constant_identifier_names

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/mock_database.dart';
import '../domain/models.dart';

// --- STUDENT PROVIDERS ---
class StudentListNotifier extends Notifier<List<Student>> {
  final MockDatabase _db = MockDatabase();

  @override
  List<Student> build() {
    return _db.getAllStudents();
  }

  void loadStudents() {
    state = _db.getAllStudents();
  }

  void addStudent({
    required String name,
    required String email,
    required String NISN,
    required String gender,
    required String address,
    String? classId,
  }) {
    _db.createStudent(
      name: name,
      email: email,
      NISN: NISN,
      gender: gender,
      address: address,
      classId: classId,
    );
    loadStudents();
  }

  void updateStudent(Student updated) {
    _db.updateStudent(updated);
    loadStudents();
  }

  void deleteStudent(String id) {
    _db.deleteStudent(id);
    loadStudents();
  }
}

final studentsProvider = NotifierProvider<StudentListNotifier, List<Student>>(() {
  return StudentListNotifier();
});

// --- CLASS PROVIDERS ---
class ClassListNotifier extends Notifier<List<ClassRoom>> {
  final MockDatabase _db = MockDatabase();

  @override
  List<ClassRoom> build() {
    return _db.getAllClasses();
  }

  void loadClasses() {
    state = _db.getAllClasses();
  }

  void addClass(String name, String grade) {
    _db.createClass(name, grade);
    loadClasses();
  }

  void updateClass(ClassRoom updated) {
    _db.updateClass(updated);
    loadClasses();
  }

  void deleteClass(String id) {
    _db.deleteClass(id);
    loadClasses();
    ref.read(studentsProvider.notifier).loadStudents(); // reload students since their classId gets set to null
  }

  void assignStudentToClass(String studentId, String classId) {
    _db.assignStudentToClass(studentId, classId);
    loadClasses();
    ref.read(studentsProvider.notifier).loadStudents(); // update students list state
  }

  void unassignStudentFromClass(String studentId, String classId) {
    _db.unassignStudentFromClass(studentId, classId);
    loadClasses();
    ref.read(studentsProvider.notifier).loadStudents();
  }
}

final classesProvider = NotifierProvider<ClassListNotifier, List<ClassRoom>>(() {
  return ClassListNotifier();
});

// --- ATTENDANCE PROVIDERS ---
class AttendanceNotifier extends Notifier<List<Attendance>> {
  final MockDatabase _db = MockDatabase();

  @override
  List<Attendance> build() {
    return _db.getAllAttendance();
  }

  void loadAttendance() {
    state = _db.getAllAttendance();
  }

  void saveAttendance({
    required String studentId,
    required String date,
    required AttendanceStatus status,
    required String notes,
  }) {
    _db.saveAttendance(
      studentId: studentId,
      date: date,
      status: status,
      notes: notes,
    );
    loadAttendance();
  }
}

final attendanceProvider = NotifierProvider<AttendanceNotifier, List<Attendance>>(() {
  return AttendanceNotifier();
});

// --- NOTIFICATION / ANNOUNCEMENTS PROVIDER ---
class NotificationNotifier extends Notifier<List<String>> {
  final MockDatabase _db = MockDatabase();

  @override
  List<String> build() {
    return _db.getNotifications();
  }

  void addAnnouncement(String message) {
    _db.addNotification(message);
    state = _db.getNotifications();
  }
}

final notificationsProvider = NotifierProvider<NotificationNotifier, List<String>>(() {
  return NotificationNotifier();
});
