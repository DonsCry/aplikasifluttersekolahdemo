# 🏫 SchoolHub Portal

[![Flutter](https://img.shields.io/badge/Flutter-v3.8.1+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-v3.0+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-v3.3.1-00bcd4?style=flat&logo=flutter&logoColor=white)](https://riverpod.dev)
[![GoRouter](https://img.shields.io/badge/GoRouter-v17.0.0-blue?style=flat)](https://pub.dev/packages/go_router)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**SchoolHub Portal** is a modern, responsive, and feature-rich School Management System dashboard built using **Flutter**. Designed with a dual-role access control (Admin & Student) and built using clean architectural practices, it provides a seamless user experience for school administration and student dashboard needs.

---

## ✨ Features

### 🔑 Authentication
- **Multi-Role Portal Access**: Role-based access control with secure login redirection.
- **Session Simulation**: Automatic redirection based on active user state (Admin ⇄ Student).
- **Profile Updates**: Seamlessly change profile information and passwords.

### 👤 Admin Portal
- **Dashboard & Analytics**: Real-time school statistics (total students, classes, attendance rates) featuring interactive visual charts powered by `fl_chart`.
- **Student Directory (CRUD)**:
  - Add new students (automatically generates default credentials and a dynamic avatar).
  - Search, view, and edit detailed student bios (NISN, gender, address, assigned class).
  - Delete student records (automatically clean up their academic registries).
- **Class Registry**:
  - View and manage class grades (e.g., X - IPA 1, XI - IPS 2).
  - Assign/reassign students to classes.
  - CRUD classes.
- **Attendance Monitoring**:
  - Log, edit, and review student attendance (Present, Absent, Sick, Leave).
  - Date and Class-specific filtering with customized comments.
- **Admin Settings**: Toggle light/dark system themes, change profile info.

### 🎓 Student Portal
- **Personal Dashboard**: Quick overview of recent attendance history, notifications, and scheduled classes.
- **Academic Schedule**: View daily subject schedules, teachers, and timings.
- **Attendance Records**: Self-monitoring portal displaying historical attendance charts and logs.
- **Detailed Bio**: Secure viewer for student registration profiles (NISN, address, gender).
- **Preferences**: Theme switching (Light & Dark mode support) powered by Riverpod and SharedPreferences.

---

## 🛠️ Tech Stack & Libraries

- **Framework**: [Flutter SDK](https://flutter.dev)
- **State Management**: [Flutter Riverpod](https://pub.dev/packages/flutter_riverpod) (for declarative, safe state binding and dependencies).
- **Routing**: [GoRouter](https://pub.dev/packages/go_router) (declarative, nested shell layouts, and guard-redirection).
- **Local Storage**: [Shared Preferences](https://pub.dev/packages/shared_preferences) (for caching user configuration and theme modes).
- **Charts & Data Viz**: [FL Chart](https://pub.dev/packages/fl_chart) (highly customizable line, bar, and pie charts).
- **Typography**: [Google Fonts](https://pub.dev/packages/google_fonts) (Inter/Outfit fonts for beautiful modern typography).
- **Avatars**: [DiceBear API](https://www.dicebear.com) (for generating custom adventurer avatars dynamically).

---

## 📁 Project Architecture

The codebase follows a **Feature-First Clean Architecture** approach, ensuring separation of concerns, scalability, and clean modularity.

```text
lib/
├── core/
│   ├── database/       # Mock database seed & store (MockDatabase)
│   ├── router/         # GoRouter declaration, routing guards & redirects
│   ├── theme/          # Light and Dark Theme config (AppTheme)
│   └── utils/          # App-wide utility classes & helpers
├── features/
│   ├── auth/           # Login screen & Auth state providers
│   ├── admin/          # Admin presentation screens (Dashboard, Students, Classes, Attendance)
│   └── student/        # Student presentation screens (Dashboard, Schedule, Attendance, Profile)
├── shared/
│   ├── domain/         # Shared domain Models (User, Student, ClassRoom, Attendance, etc.)
│   └── presentation/   # Shared providers (Theme, etc.)
└── main.dart           # App entry point & initialization
```

---

## 🔑 Test Credentials

The application uses an in-memory `MockDatabase` initialized with seed data. Use the credentials below to log in and explore the app:

### 👨‍💼 Administrator
* **Email:** `admin@school.com`
* **Password:** `admin123`

### 🧑‍🎓 Students
* **Email:** `student1@school.com` | `student2@school.com` | `student3@school.com`
* **Password:** `student123`

---

## 🚀 Getting Started

To run the project locally, follow these steps:

### Prerequisites
Make sure you have Flutter installed on your machine. You can verify this by running:
```bash
flutter doctor
```

### Installation

1. **Clone the Repository**
   ```bash
   git clone https://github.com/your-username/school_dashboard_app.git
   cd school_dashboard_app
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the Application**
   ```bash
   flutter run
   ```

---

## 📱 Supported Platforms
- 📱 Android
- 🍏 iOS
- 💻 Windows
- 🍎 macOS
- 🐧 Linux
- 🌐 Web
