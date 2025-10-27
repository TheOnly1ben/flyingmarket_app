# 🌟 Flyingmarket - Stock & Sales Tracking System

<div align="center">
  
  **A comprehensive Flutter + Firebase system for tracking stock and sales across multiple phone and accessories retail branches**
  
  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
</div>

## 📱 Project Overview

**Flyingmarket** is a modern, efficient stock and sales tracking system designed for phone and phone accessories retail operations. The system supports **6 retail branches** across Dar es Salaam, Tanzania, with role-based access for administrators and shop workers.

### 🏪 Supported Branches
- **Tarangire** - Main Branch
- **Serengeti** - City Center
- **Kilimanjaro** - North District  
- **Dodoma** - Central Location
- **Mwenge** - University Area
- **Congo** - Commercial District

### 👥 User Roles
- **1 Administrator** - Full system access and management
- **6 Shop Workers** - Branch-specific operations (one per shop)

## ✨ Key Features

### 🔧 Admin Capabilities
- ✅ Full access to all shops and data
- ✅ Product management (Add, Edit, Remove)
- ✅ Stock level monitoring across all branches
- ✅ Sales analytics and reporting
- ✅ Restock request approval workflow
- ✅ PDF report generation (Weekly/Monthly)
- ✅ User management and role assignment
- ✅ Low-stock alerts and notifications
- ✅ System activity logging

### 🏪 Worker Capabilities  
- ✅ Shop-specific stock viewing
- ✅ Sales transaction recording
- ✅ Restock request submission
- ✅ Branch-specific analytics
- ✅ Notification management
- ✅ Profile management

### 🎨 Design System
- **Primary Theme**: Gold-based Material 3 design
- **Languages**: English & Swahili support
- **Responsive**: Android & Web platforms
- **Modern UI**: Material 3 components with gold accents

## 🏗️ Technical Architecture

### 📦 Tech Stack
```yaml
Frontend Framework: Flutter 3.x
State Management: Riverpod
Database: Cloud Firestore  
Authentication: Firebase Auth
Notifications: Firebase Cloud Messaging
Analytics: Firebase Analytics
Crash Reporting: Firebase Crashlytics
PDF Generation: pdf package
Charts: fl_chart
UI Components: Material 3
```

### 🗂️ Project Structure
```
lib/
├── models/                 # Data models with Firestore integration
│   ├── user.dart          # Admin/Worker user model
│   ├── shop.dart          # Branch/shop model  
│   ├── product.dart       # Product catalog model
│   ├── stock.dart         # Inventory tracking model
│   ├── sale.dart          # Sales transaction model
│   ├── restock_request.dart # Restock workflow model
│   └── notification.dart   # System notifications model
├── services/              # Business logic & Firebase integration
│   ├── auth_service.dart  # Authentication management
│   └── firestore_service.dart # Database operations
├── screens/               # UI screens organized by user role
│   ├── auth/             # Login & authentication screens
│   ├── admin/            # Administrator dashboard & features
│   └── worker/           # Shop worker interface
├── theme/                # Gold-themed Material 3 design system
│   └── app_theme.dart    # Comprehensive theme configuration
├── utils/                # Utilities & constants
│   ├── constants.dart    # App-wide constants
│   └── validators.dart   # Form validation utilities
├── app.dart             # Main app configuration
└── main.dart            # App entry point with Firebase initialization
```

## 🚀 Getting Started

### 📋 Prerequisites
- **Flutter SDK**: 3.19.0 or higher
- **Dart SDK**: 3.9.2 or higher  
- **Firebase Project**: Set up with Authentication & Firestore
- **IDE**: VS Code or Android Studio with Flutter extensions

### 🔧 Installation Steps

#### 1. Clone the Repository
```bash
git clone https://github.com/yourusername/flyingmarket_app.git
cd flyingmarket_app
```

#### 2. Install Dependencies
```bash
flutter pub get
```

#### 3. Generate Code (Freezed Models)
```bash
dart run build_runner build --delete-conflicting-outputs
```

#### 4. Firebase Setup

##### A. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create new project: "Flyingmarket"
3. Enable Authentication (Email/Password)
4. Create Firestore database in production mode

##### B. Configure Firebase for Flutter
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (run in project root)
flutterfire configure
```

##### C. Update Firebase Options
Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase configuration.

### 🏃‍♂️ Running the Application

#### Development Mode
```bash
# Android
flutter run

# Web  
flutter run -d chrome

# Release build
flutter build apk --release
flutter build web --release
```

## 🔐 Authentication & Demo Accounts

### Demo Admin Account
```
Email: admin@flyingmarket.com
Password: 123456
Role: Administrator
Access: Full system management
```

### Demo Worker Account
```
Email: worker@flyingmarket.com
Password: 123456
Role: Worker
Access: Shop-specific operations
```

## 📊 System Architecture

The system follows a clean architecture pattern with:

- **Models**: Immutable data classes with Firestore integration
- **Services**: Business logic and Firebase operations
- **Providers**: Riverpod state management
- **Screens**: Role-based UI components
- **Utils**: Shared utilities and constants

## 🔧 Development

### Code Generation
```bash
# Generate freezed models and providers
dart run build_runner build --delete-conflicting-outputs

# Watch for changes during development
dart run build_runner watch
```

### Testing
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## 📱 Platform Support

- **Android**: Minimum SDK 21, Target SDK 34
- **Web**: Modern browsers with responsive design
- **iOS**: Future support planned

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and ensure code quality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License. See the LICENSE file for details.

---

<div align="center">
  <strong>Built with ❤️ for Flyingmarket retail operations</strong>
  
  **Version 1.0.0** | **October 2024**
</div>
