// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

enum UserRole {
  admin,
  student,
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String avatarUrl;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatarUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'avatarUrl': avatarUrl,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] == 'admin' ? UserRole.admin : UserRole.student,
      avatarUrl: map['avatarUrl'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory AppUser.fromJson(String source) => AppUser.fromMap(json.decode(source));
}

class Student {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String? classId;
  final String avatarUrl;
  final String NISN;
  final String gender;
  final String address;

  Student({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.classId,
    required this.avatarUrl,
    required this.NISN,
    required this.gender,
    required this.address,
  });

  Student copyWith({
    String? id,
    String? userId,
    String? name,
    String? email,
    String? classId,
    String? avatarUrl,
    String? NISN,
    String? gender,
    String? address,
  }) {
    return Student(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      classId: classId ?? this.classId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      NISN: NISN ?? this.NISN,
      gender: gender ?? this.gender,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'classId': classId,
      'avatarUrl': avatarUrl,
      'NISN': NISN,
      'gender': gender,
      'address': address,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      classId: map['classId'],
      avatarUrl: map['avatarUrl'] ?? '',
      NISN: map['NISN'] ?? '',
      gender: map['gender'] ?? '',
      address: map['address'] ?? '',
    );
  }
}

class ClassRoom {
  final String id;
  final String name;
  final String grade;
  final List<String> studentIds;

  ClassRoom({
    required this.id,
    required this.name,
    required this.grade,
    required this.studentIds,
  });

  ClassRoom copyWith({
    String? id,
    String? name,
    String? grade,
    List<String>? studentIds,
  }) {
    return ClassRoom(
      id: id ?? this.id,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      studentIds: studentIds ?? this.studentIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'grade': grade,
      'studentIds': studentIds,
    };
  }

  factory ClassRoom.fromMap(Map<String, dynamic> map) {
    return ClassRoom(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      grade: map['grade'] ?? '',
      studentIds: List<String>.from(map['studentIds'] ?? []),
    );
  }
}

enum AttendanceStatus {
  hadir,
  sakit,
  izin,
  alfa,
}

class Attendance {
  final String id;
  final String studentId;
  final String date; // YYYY-MM-DD
  final AttendanceStatus status;
  final String notes;

  Attendance({
    required this.id,
    required this.studentId,
    required this.date,
    required this.status,
    required this.notes,
  });

  Attendance copyWith({
    String? id,
    String? studentId,
    String? date,
    AttendanceStatus? status,
    String? notes,
  }) {
    return Attendance(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'date': date,
      'status': status.name,
      'notes': notes,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      date: map['date'] ?? '',
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == (map['status'] ?? 'hadir'),
        orElse: () => AttendanceStatus.hadir,
      ),
      notes: map['notes'] ?? '',
    );
  }
}

class LessonSchedule {
  final String id;
  final String classId;
  final String subjectName;
  final String teacherName;
  final String dayOfWeek; // Monday, Tuesday, etc.
  final String startTime; // HH:mm
  final String endTime; // HH:mm

  LessonSchedule({
    required this.id,
    required this.classId,
    required this.subjectName,
    required this.teacherName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'subjectName': subjectName,
      'teacherName': teacherName,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  factory LessonSchedule.fromMap(Map<String, dynamic> map) {
    return LessonSchedule(
      id: map['id'] ?? '',
      classId: map['classId'] ?? '',
      subjectName: map['subjectName'] ?? '',
      teacherName: map['teacherName'] ?? '',
      dayOfWeek: map['dayOfWeek'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
    );
  }
}
