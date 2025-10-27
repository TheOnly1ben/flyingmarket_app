/// App-wide constants for Flyingmarket
class AppConstants {
  // App Information
  static const String appName = 'Flyingmarket';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Stock and Sales Tracking System for Phone and Accessories Retail';

  // Company Information
  static const String companyName = 'Flyingmarket Ltd';
  static const String companyLocation = 'Dar es Salaam, Tanzania';

  // Shop Branches
  static const List<String> shopBranches = [
    'Tarangire',
    'Serengeti',
    'Kilimanjaro',
    'Dodoma',
    'Mwenge',
    'Congo',
  ];

  // Product Categories
  static const List<String> productCategories = [
    'Phone',
    'Accessory',
    'Charger',
    'Watch',
    'Headphones',
    'Case',
    'Screen Protector',
    'Cable',
    'Power Bank',
    'Other',
  ];

  // Payment Methods
  static const List<String> paymentMethods = [
    'Cash',
    'M-Pesa',
    'TigoPesa',
    'Airtel Money',
    'Bank Transfer',
    'Card',
  ];

  // User Roles
  static const String adminRole = 'admin';
  static const String workerRole = 'worker';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String shopsCollection = 'shops';
  static const String productsCollection = 'products';
  static const String salesCollection = 'sales';
  static const String stocksCollection = 'stocks';
  static const String restockRequestsCollection = 'restockRequests';
  static const String notificationsCollection = 'notifications';

  // App Settings
  static const int defaultReorderLevel = 10;
  static const int maxStockQuantity = 10000;
  static const int notificationLimit = 50;
  static const int salesHistoryDays = 90;
  static const int lowStockThreshold = 5;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardElevation = 4.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);

  // Validation Rules
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxProductNameLength = 100;
  static const int maxDescriptionLength = 500;

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String reportDateFormat = 'MMMM yyyy';

  // Currency
  static const String currency = 'TZS';
  static const String currencySymbol = 'Tsh';

  // Error Messages
  static const String networkError =
      'Network connection error. Please check your internet connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError =
      'An unexpected error occurred. Please try again.';
  static const String authError =
      'Authentication failed. Please check your credentials.';
  static const String permissionError =
      'You do not have permission to perform this action.';

  // Success Messages
  static const String loginSuccess = 'Successfully logged in!';
  static const String logoutSuccess = 'Successfully logged out!';
  static const String saveSuccess = 'Data saved successfully!';
  static const String updateSuccess = 'Data updated successfully!';
  static const String deleteSuccess = 'Data deleted successfully!';

  // Notification Types
  static const String lowStockNotification = 'Low Stock Alert';
  static const String restockRequestNotification = 'Restock Request';
  static const String restockApprovedNotification = 'Restock Approved';
  static const String restockRejectedNotification = 'Restock Rejected';

  // Report Types
  static const String dailyReport = 'Daily Report';
  static const String weeklyReport = 'Weekly Report';
  static const String monthlyReport = 'Monthly Report';
  static const String yearlyReport = 'Yearly Report';

  // File Extensions
  static const String pdfExtension = '.pdf';
  static const String csvExtension = '.csv';
  static const String jsonExtension = '.json';

  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 5);

  // Cache Durations
  static const Duration shortCache = Duration(minutes: 5);
  static const Duration mediumCache = Duration(hours: 1);
  static const Duration longCache = Duration(days: 1);

  // Regex Patterns
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\+?[0-9]{10,15}$';
  static const String pricePattern = r'^\d+(\.\d{1,2})?$';

  // Image Configuration
  static const double maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  static const double thumbnailSize = 100.0;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Search
  static const int minSearchLength = 2;
  static const Duration searchDebounce = Duration(milliseconds: 500);
}
