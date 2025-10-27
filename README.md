# 🌟 Flyingmarket - Enhanced Business Management System

<div align="center">
  
  **A comprehensive Flutter app with enhanced admin and worker dashboards for multi-branch retail operations**
  
  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
</div>

## 📱 Project Overview

**Flyingmarket** is a modern, comprehensive business management system designed for multi-branch retail operations. The system features enhanced admin and worker dashboards with complete navigation systems and role-based access control.

### 🏪 Supported Branches
- **Tarangire** - Main Branch
- **Serengeti** - City Center
- **Kilimanjaro** - North District  
- **Dodoma** - Central Location
- **Mwenge** - University Area
- **Congo** - Commercial District

### 👥 User Roles
- **Administrator** - Full system access with 10 management screens
- **Shop Workers** - Branch-specific operations with 8 relevant screens (one per shop)

## ✨ Latest Enhancements

### 🚀 Enhanced Admin Dashboard Features
- ✅ **10 Navigation Options**: Manage Shops, Products, Analytics, Reports, Transactions, Customers, Sales, Stock, Users, Settings
- ✅ **New User Management System**: Complete CRUD operations with role-based shop assignment
- ✅ **Improved UI**: Better grid layout with distinct colors for each navigation card
- ✅ **Smart Navigation**: Role-aware navigation system throughout all screens

### 👷 Enhanced Worker Dashboard Features  
- ✅ **8 Navigation Options**: Sales Recording, Stock Management, Transaction History, Customer Management, Product Catalog, Reports, Analytics, Settings
- ✅ **Shop-Specific Context**: Workers see information relevant to their assigned shop
- ✅ **Role-Based Access**: Appropriate functionality for worker permissions
- ✅ **Professional Interface**: Consistent design with admin dashboard

### 🔐 Authentication & Navigation Improvements
- ✅ **Fixed Worker Login Issues**: Resolved "Bad state: No element" error
- ✅ **Robust Role Parsing**: Enhanced UserRole handling with fallback mechanisms
- ✅ **Data Initialization Fixes**: Proper loading sequence to prevent race conditions
- ✅ **Smart Back Navigation**: Context-aware navigation based on user roles

### 🎨 UI/UX Enhancements
- ✅ **Consistent AppBar Styling**: Professional appearance across all screens
- ✅ **Enhanced Navigation Cards**: Professional icons and color coding
- ✅ **Improved Loading States**: Better user feedback during operations
- ✅ **Enhanced Floating Action Buttons**: Improved accessibility and styling

## 🚀 Getting Started

### 📋 Prerequisites
- **Flutter SDK**: 3.19.0 or higher
- **Dart SDK**: 3.9.2 or higher  
- **IDE**: VS Code or Android Studio with Flutter extensions

### 🔧 Installation Steps

#### 1. Clone the Repository
```bash
git clone https://github.com/TheOnly1ben/flyingmarket_app.git
cd flyingmarket_app
```

#### 2. Install Dependencies
```bash
flutter pub get
```

#### 3. Run the Application
```bash
# Development mode (uses simple authentication)
flutter run lib/main_simple.dart

# Full Firebase mode
flutter run
```

## 🔐 Demo Accounts

### Admin Account
```
Email: admin@flyingmarket.com
Password: password123
Role: Administrator
Access: Full system with 10 management screens
```

### Worker Accounts
```
Tarangire Branch:  worker1@flyingmarket.com / password123
Serengeti Branch:  worker2@flyingmarket.com / password123
Kilimanjaro Branch: worker3@flyingmarket.com / password123
Dodoma Branch:     worker4@flyingmarket.com / password123
Mwenge Branch:     worker5@flyingmarket.com / password123
Congo Branch:      worker6@flyingmarket.com / password123
```

## 📊 System Features

### 🔧 Admin Dashboard (10 Screens)
1. **Manage Shops** - Branch management and configuration
2. **Manage Products** - Product catalog management
3. **Analytics & Insights** - Business analytics and insights
4. **Reports & Analytics** - Comprehensive reporting system
5. **Transaction History** - Complete transaction tracking
6. **Customer Management** - Customer relationship management
7. **Sales Recording** - Point-of-sale functionality
8. **Stock Management** - Inventory control system
9. **User Management** - User administration (NEW)
10. **Settings** - App configuration and preferences

### 👷 Worker Dashboard (8 Screens)
1. **Record Sale** - Point-of-sale transactions
2. **View Stock** - Inventory viewing for assigned shop
3. **Transaction History** - Shop-specific transaction records
4. **Customer Management** - Customer relationship tools
5. **Product Catalog** - Product information browsing
6. **Reports** - Shop performance reports
7. **Settings** - Personal preferences
8. **Analytics** - Shop-specific analytics

### 🎯 User Management System (NEW)
- ✅ **Complete CRUD Operations**: Add, edit, delete users
- ✅ **Role-Based Assignment**: Assign workers to specific shops
- ✅ **Search & Filter**: Find users by name, email, or role
- ✅ **User Profile Management**: Comprehensive user information
- ✅ **Password Management**: Reset and update capabilities

---

<div align="center">
  <strong>Built with ❤️ for enhanced business management</strong>
  
  **Version 2.0.0** | **October 2025** | **Enhanced Navigation System**
</div>