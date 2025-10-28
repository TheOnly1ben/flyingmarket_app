import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business_models.dart';

class CloudNotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static bool _developmentMode = false;

  // Notification preferences keys
  static const String _lowStockAlertsKey = 'low_stock_alerts';
  static const String _salesSummariesKey = 'sales_summaries';
  static const String _customerNotificationsKey = 'customer_notifications';
  static const String _marketingNotificationsKey = 'marketing_notifications';

  static void setDevelopmentMode(bool enabled) {
    _developmentMode = enabled;
  }

  // Initialize FCM with enhanced features
  Future<void> initialize() async {
    // Check if we should run in development mode
    if (_developmentMode) {
      print('🔥 Notifications: Running in development mode');
      return;
    }

    try {
      // Request permission for notifications
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ FCM: User granted permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ FCM: User granted provisional permission');
      } else {
        print('❌ FCM: User declined or has not accepted permission');
        return;
      }

      // Get FCM token
      String? token = await _messaging.getToken();
      print('📱 FCM Token: $token');

      // Set up message handlers
      await _setupMessageHandlers();

      // Subscribe to role-based topics
      await _subscribeToTopics();

      print('🔥 Firebase Cloud Messaging initialized successfully');
    } catch (e) {
      print('❌ FCM initialization failed: $e');
    }
  }

  // Subscribe to role-based notification topics
  Future<void> _subscribeToTopics() async {
    try {
      // Subscribe to general topics
      await _messaging.subscribeToTopic('all_users');
      await _messaging.subscribeToTopic('app_updates');

      print('✅ Subscribed to notification topics');
    } catch (e) {
      print('❌ Failed to subscribe to topics: $e');
    }
  }

  // Subscribe to role-specific topics
  Future<void> subscribeToRoleTopics(UserRole role, {String? shopId}) async {
    if (_developmentMode) return;

    try {
      switch (role) {
        case UserRole.admin:
          await _messaging.subscribeToTopic('admin_notifications');
          await _messaging.subscribeToTopic('sales_summaries');
          await _messaging.subscribeToTopic('system_alerts');
          break;
        case UserRole.worker:
          await _messaging.subscribeToTopic('worker_notifications');
          if (shopId != null) {
            await _messaging.subscribeToTopic('shop_$shopId');
          }
          break;
      }
      print('✅ Subscribed to role-specific topics for $role');
    } catch (e) {
      print('❌ Failed to subscribe to role topics: $e');
    }
  }

  // Send low stock alert
  Future<void> sendLowStockAlert({
    required String productName,
    required int currentStock,
    required int reorderLevel,
    required String shopId,
    List<String>? userTokens,
  }) async {
    if (_developmentMode) {
      print(
        '📢 [DEV] Low stock alert: $productName has $currentStock units (reorder at $reorderLevel)',
      );
      return;
    }

    final preferences = await getNotificationPreferences();
    if (!preferences.lowStockAlerts) return;

    try {
      // In a real implementation, this would call your backend API
      // which would send FCM notifications to specific users/topics
      print('📢 Sending low stock alert for $productName');
    } catch (e) {
      print('❌ Failed to send low stock alert: $e');
    }
  }

  // Send daily sales summary
  Future<void> sendDailySalesSummary({
    required double totalSales,
    required int totalTransactions,
    required String topProduct,
    String? shopId,
  }) async {
    if (_developmentMode) {
      print(
        '📊 [DEV] Daily sales summary: \$${totalSales.toStringAsFixed(2)} from $totalTransactions transactions',
      );
      return;
    }

    final preferences = await getNotificationPreferences();
    if (!preferences.salesSummaries) return;

    try {
      // Send to admin users and shop managers
      print('📊 Sending daily sales summary');
    } catch (e) {
      print('❌ Failed to send sales summary: $e');
    }
  }

  // Send customer purchase confirmation
  Future<void> sendPurchaseConfirmation({
    required String customerName,
    required String productName,
    required double amount,
    required int loyaltyPointsEarned,
    String? customerToken,
  }) async {
    if (_developmentMode) {
      print(
        '🛒 [DEV] Purchase confirmation: $customerName bought $productName for \$${amount.toStringAsFixed(2)}',
      );
      return;
    }

    final preferences = await getNotificationPreferences();
    if (!preferences.customerNotifications) return;

    try {
      // Send to specific customer
      print('🛒 Sending purchase confirmation to $customerName');
    } catch (e) {
      print('❌ Failed to send purchase confirmation: $e');
    }
  }

  // Send loyalty milestone notification
  Future<void> sendLoyaltyMilestoneNotification({
    required String customerName,
    required String milestone,
    required int points,
    String? customerToken,
  }) async {
    if (_developmentMode) {
      print(
        '⭐ [DEV] Loyalty milestone: $customerName reached $milestone with $points points',
      );
      return;
    }

    try {
      print('⭐ Sending loyalty milestone notification to $customerName');
    } catch (e) {
      print('❌ Failed to send loyalty notification: $e');
    }
  }

  // Send marketing/promotional notifications
  Future<void> sendPromotionalNotification({
    required String title,
    required String message,
    String? imageUrl,
    String? actionUrl,
    List<String>? targetSegments,
  }) async {
    if (_developmentMode) {
      print('🎯 [DEV] Promotional notification: $title - $message');
      return;
    }

    final preferences = await getNotificationPreferences();
    if (!preferences.marketingNotifications) return;

    try {
      print('🎯 Sending promotional notification: $title');
    } catch (e) {
      print('❌ Failed to send promotional notification: $e');
    }
  }

  // Get notification preferences
  Future<NotificationPreferences> getNotificationPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    return NotificationPreferences(
      lowStockAlerts: prefs.getBool(_lowStockAlertsKey) ?? true,
      salesSummaries: prefs.getBool(_salesSummariesKey) ?? true,
      customerNotifications: prefs.getBool(_customerNotificationsKey) ?? true,
      marketingNotifications:
          prefs.getBool(_marketingNotificationsKey) ?? false,
    );
  }

  // Update notification preferences
  Future<void> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_lowStockAlertsKey, preferences.lowStockAlerts);
    await prefs.setBool(_salesSummariesKey, preferences.salesSummaries);
    await prefs.setBool(
      _customerNotificationsKey,
      preferences.customerNotifications,
    );
    await prefs.setBool(
      _marketingNotificationsKey,
      preferences.marketingNotifications,
    );

    print('✅ Notification preferences updated');
  }

  // Setup message handlers
  Future<void> _setupMessageHandlers() async {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📨 Received foreground message: ${message.notification?.title}');
      _handleForegroundMessage(message);
    });

    // Handle messages when app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print(
        '📨 App opened from background message: ${message.notification?.title}',
      );
      _handleBackgroundMessage(message);
    });

    // Handle messages when app is terminated
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      print(
        '📨 App launched from terminated state: ${initialMessage.notification?.title}',
      );
      _handleTerminatedMessage(initialMessage);
    }
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    // Show in-app notification or update UI
    // This would typically show a banner or dialog
    print('Foreground message data: ${message.data}');
  }

  // Handle background messages
  void _handleBackgroundMessage(RemoteMessage message) {
    // Navigate to relevant screen based on message data
    print('Background message data: ${message.data}');
    // TODO: Implement navigation logic
  }

  // Handle terminated app messages
  void _handleTerminatedMessage(RemoteMessage message) {
    // Navigate to relevant screen based on message data
    print('Terminated message data: ${message.data}');
    // TODO: Implement navigation logic
  }

  // Subscribe to topic notifications
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      print('✅ Subscribed to topic: $topic');
    } catch (e) {
      print('❌ Failed to subscribe to topic $topic: $e');
    }
  }

  // Unsubscribe from topic notifications
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      print('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      print('❌ Failed to unsubscribe from topic $topic: $e');
    }
  }

  // Setup role-based subscriptions
  Future<void> setupRoleBasedSubscriptions(AppUser user) async {
    // Subscribe to general notifications
    await subscribeToTopic('general');

    if (user.role == UserRole.admin) {
      // Admin subscriptions
      await subscribeToTopic('admin_alerts');
      await subscribeToTopic('sales_reports');
      await subscribeToTopic('low_stock_alerts');
      await subscribeToTopic('restock_requests');
    } else if (user.role == UserRole.worker && user.shopId != null) {
      // Worker subscriptions (shop-specific)
      await subscribeToTopic('worker_alerts');
      await subscribeToTopic('shop_${user.shopId}');
      await subscribeToTopic('new_stock_${user.shopId}');
    }
  }

  // Remove role-based subscriptions (on logout)
  Future<void> removeAllSubscriptions(AppUser user) async {
    await unsubscribeFromTopic('general');
    await unsubscribeFromTopic('admin_alerts');
    await unsubscribeFromTopic('sales_reports');
    await unsubscribeFromTopic('low_stock_alerts');
    await unsubscribeFromTopic('restock_requests');
    await unsubscribeFromTopic('worker_alerts');

    if (user.shopId != null) {
      await unsubscribeFromTopic('shop_${user.shopId}');
      await unsubscribeFromTopic('new_stock_${user.shopId}');
    }
  }

  // Get FCM token for server-side targeting
  Future<String?> getFCMToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      print('❌ Failed to get FCM token: $e');
      return null;
    }
  }

  // Send notification types (would be called from server/cloud functions)
  Map<String, dynamic> createLowStockNotification({
    required String productName,
    required String shopName,
    required int currentStock,
    required int reorderLevel,
  }) {
    return {
      'notification': {
        'title': '📦 Low Stock Alert',
        'body':
            '$productName in $shopName is running low ($currentStock left, reorder at $reorderLevel)',
      },
      'data': {
        'type': 'low_stock',
        'productName': productName,
        'shopName': shopName,
        'currentStock': currentStock.toString(),
        'reorderLevel': reorderLevel.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      },
    };
  }

  Map<String, dynamic> createSaleNotification({
    required String productName,
    required String shopName,
    required double amount,
    required String customerName,
  }) {
    return {
      'notification': {
        'title': '💰 New Sale',
        'body':
            '$productName sold in $shopName for \$${amount.toStringAsFixed(2)} to $customerName',
      },
      'data': {
        'type': 'new_sale',
        'productName': productName,
        'shopName': shopName,
        'amount': amount.toString(),
        'customerName': customerName,
        'timestamp': DateTime.now().toIso8601String(),
      },
    };
  }

  Map<String, dynamic> createRestockNotification({
    required String productName,
    required String shopName,
    required int quantity,
  }) {
    return {
      'notification': {
        'title': '📦 Stock Updated',
        'body': '$productName restocked in $shopName (+$quantity units)',
      },
      'data': {
        'type': 'restock',
        'productName': productName,
        'shopName': shopName,
        'quantity': quantity.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      },
    };
  }

  Map<String, dynamic> createNewProductNotification({
    required String productName,
    required String category,
    required double price,
  }) {
    return {
      'notification': {
        'title': '🆕 New Product Added',
        'body': '$productName ($category) - \$${price.toStringAsFixed(2)}',
      },
      'data': {
        'type': 'new_product',
        'productName': productName,
        'category': category,
        'price': price.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      },
    };
  }

  // Show local notification (for foreground messages)
  void showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) {
    // This would typically use flutter_local_notifications package
    // For now, we'll use a simple print statement
    print('🔔 Local Notification: $title - $body');

    // TODO: Implement actual local notification display
    // This could show a SnackBar, Dialog, or banner notification
  }
}

// Background message handler (top-level function required by FCM)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📨 Background message received: ${message.notification?.title}');

  // Handle background message logic here
  // This runs even when the app is terminated
}

// Providers
final cloudNotificationServiceProvider = Provider<CloudNotificationService>((
  ref,
) {
  return CloudNotificationService();
});

// FCM token provider
final fcmTokenProvider = FutureProvider<String?>((ref) async {
  final notificationService = ref.watch(cloudNotificationServiceProvider);
  return await notificationService.getFCMToken();
});

// Notification setup provider (called after login)
final notificationSetupProvider = FutureProvider.family<void, AppUser>((
  ref,
  user,
) async {
  final notificationService = ref.watch(cloudNotificationServiceProvider);
  await notificationService.initialize();
  await notificationService.setupRoleBasedSubscriptions(user);
});
