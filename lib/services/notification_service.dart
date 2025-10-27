import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import '../models/business_models.dart';
import '../services/data_service.dart';
import '../providers/app_providers.dart';

/// Notification system for FlyingMarket
/// Handles low-stock alerts and other business notifications

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? actionData; // JSON string with action data
  final NotificationPriority priority;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionData,
    this.priority = NotificationPriority.normal,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    String? actionData,
    NotificationPriority? priority,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      actionData: actionData ?? this.actionData,
      priority: priority ?? this.priority,
    );
  }
}

enum NotificationType {
  lowStock,
  salesTarget,
  systemUpdate,
  stockUpdate,
  newProduct,
}

enum NotificationPriority { low, normal, high, critical }

// Notification Provider
final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<AppNotification>>((ref) {
      return NotificationNotifier(ref.read(dataServiceProvider));
    });

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  final DataService _dataService;

  NotificationNotifier(this._dataService) : super([]) {
    _checkForNotifications();
  }

  void _checkForNotifications() {
    _checkLowStockNotifications();
  }

  void _checkLowStockNotifications() {
    final lowStockItems = _dataService.getLowStockItems();

    for (final stock in lowStockItems) {
      final product = _dataService.getProductById(stock.productId);
      final shop = _dataService.getShopById(stock.shopId);

      if (product != null && shop != null) {
        // Check if we already have a notification for this stock item
        final existingNotification = state.firstWhere(
          (n) =>
              n.type == NotificationType.lowStock &&
              n.actionData?.contains(stock.id) == true,
          orElse: () => AppNotification(
            id: '',
            title: '',
            message: '',
            type: NotificationType.lowStock,
            timestamp: DateTime.now(),
          ),
        );

        if (existingNotification.id.isEmpty) {
          // Create new low stock notification
          final notification = AppNotification(
            id: 'low_stock_${stock.id}_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Low Stock Alert',
            message:
                '${product.name} at ${shop.name} has only ${stock.quantity} items left',
            type: NotificationType.lowStock,
            timestamp: DateTime.now(),
            priority: stock.quantity <= 2
                ? NotificationPriority.critical
                : NotificationPriority.high,
            actionData:
                '{"stockId":"${stock.id}","productId":"${stock.productId}","shopId":"${stock.shopId}"}',
          );

          state = [...state, notification];
        }
      }
    }
  }

  void addNotification(AppNotification notification) {
    state = [...state, notification];
  }

  void markAsRead(String notificationId) {
    state = state.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();
  }

  void markAllAsRead() {
    state = state
        .map((notification) => notification.copyWith(isRead: true))
        .toList();
  }

  void removeNotification(String notificationId) {
    state = state
        .where((notification) => notification.id != notificationId)
        .toList();
  }

  void clearAllNotifications() {
    state = [];
  }

  List<AppNotification> getUnreadNotifications() {
    return state.where((notification) => !notification.isRead).toList();
  }

  List<AppNotification> getNotificationsByType(NotificationType type) {
    return state.where((notification) => notification.type == type).toList();
  }

  List<AppNotification> getCriticalNotifications() {
    return state
        .where(
          (notification) =>
              notification.priority == NotificationPriority.critical &&
              !notification.isRead,
        )
        .toList();
  }

  void addSalesTargetNotification(String shopId, double target, double actual) {
    final shop = _dataService.getShopById(shopId);
    if (shop == null) return;

    final isTargetMet = actual >= target;
    final notification = AppNotification(
      id: 'sales_target_${shopId}_${DateTime.now().millisecondsSinceEpoch}',
      title: isTargetMet ? 'Sales Target Achieved!' : 'Sales Target Update',
      message: isTargetMet
          ? '${shop.name} has reached the sales target of \$${target.toStringAsFixed(2)}'
          : '${shop.name} sales: \$${actual.toStringAsFixed(2)} of \$${target.toStringAsFixed(2)} target',
      type: NotificationType.salesTarget,
      timestamp: DateTime.now(),
      priority: isTargetMet
          ? NotificationPriority.high
          : NotificationPriority.normal,
      actionData: '{"shopId":"$shopId","target":$target,"actual":$actual}',
    );

    addNotification(notification);
  }

  void addStockUpdateNotification(
    String productId,
    String shopId,
    int oldQuantity,
    int newQuantity,
    String updatedBy,
  ) {
    final product = _dataService.getProductById(productId);
    final shop = _dataService.getShopById(shopId);

    if (product == null || shop == null) return;

    final difference = newQuantity - oldQuantity;
    final action = difference > 0 ? 'added' : 'removed';

    final notification = AppNotification(
      id: 'stock_update_${productId}_${shopId}_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Stock Updated',
      message:
          '${difference.abs()} ${product.name} $action at ${shop.name} by $updatedBy',
      type: NotificationType.stockUpdate,
      timestamp: DateTime.now(),
      priority: NotificationPriority.normal,
      actionData:
          '{"productId":"$productId","shopId":"$shopId","oldQuantity":$oldQuantity,"newQuantity":$newQuantity}',
    );

    addNotification(notification);
  }

  void addNewProductNotification(Product product) {
    final notification = AppNotification(
      id: 'new_product_${product.id}_${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Product Added',
      message: '${product.name} has been added to the catalog',
      type: NotificationType.newProduct,
      timestamp: DateTime.now(),
      priority: NotificationPriority.normal,
      actionData: '{"productId":"${product.id}"}',
    );

    addNotification(notification);
  }

  // Refresh notifications (call this periodically or after data changes)
  void refreshNotifications() {
    // Remove old low stock notifications and check again
    state = state.where((n) => n.type != NotificationType.lowStock).toList();
    _checkLowStockNotifications();
  }
}

// Provider for unread notification count
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationProvider);
  return notifications.where((n) => !n.isRead).length;
});

// Provider for critical notifications count
final criticalNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationProvider);
  return notifications
      .where((n) => n.priority == NotificationPriority.critical && !n.isRead)
      .length;
});

class NotificationService {
  static const Map<NotificationType, String> _typeIcons = {
    NotificationType.lowStock: '⚠️',
    NotificationType.salesTarget: '🎯',
    NotificationType.systemUpdate: '🔄',
    NotificationType.stockUpdate: '📦',
    NotificationType.newProduct: '✨',
  };

  static const Map<NotificationPriority, String> _priorityColors = {
    NotificationPriority.low: '#808080',
    NotificationPriority.normal: '#1976D2',
    NotificationPriority.high: '#FF9800',
    NotificationPriority.critical: '#F44336',
  };

  static String getTypeIcon(NotificationType type) {
    return _typeIcons[type] ?? '📢';
  }

  static String getPriorityColor(NotificationPriority priority) {
    return _priorityColors[priority] ?? '#1976D2';
  }

  static String getTypeDisplayName(NotificationType type) {
    switch (type) {
      case NotificationType.lowStock:
        return 'Low Stock';
      case NotificationType.salesTarget:
        return 'Sales Target';
      case NotificationType.systemUpdate:
        return 'System Update';
      case NotificationType.stockUpdate:
        return 'Stock Update';
      case NotificationType.newProduct:
        return 'New Product';
    }
  }

  static String getPriorityDisplayName(NotificationPriority priority) {
    switch (priority) {
      case NotificationPriority.low:
        return 'Low';
      case NotificationPriority.normal:
        return 'Normal';
      case NotificationPriority.high:
        return 'High';
      case NotificationPriority.critical:
        return 'Critical';
    }
  }
}

// Firebase Cloud Messaging integration
class FCMService {
  static const String _tokenKey = 'fcm_token';

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final SharedPreferences _prefs;

  FCMService(this._prefs);

  // Initialize FCM
  Future<void> initialize() async {
    try {
      // Request permissions
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        developer.log('FCM: User granted notification permissions');

        // Get FCM token
        final token = await _messaging.getToken();
        if (token != null) {
          await _saveToken(token);
          developer.log('FCM Token: $token');
        }

        // Configure message handlers
        await _configureMessageHandlers();

        // Subscribe to topics
        await _subscribeToTopics();
      } else {
        developer.log('FCM: User denied notification permissions');
      }
    } catch (e) {
      developer.log('FCM: Error initializing: $e');
    }
  }

  Future<void> _configureMessageHandlers() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      developer.log('FCM: Received foreground message: ${message.messageId}');
      _handleForegroundMessage(message);
    });

    // Handle background message taps
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      developer.log('FCM: Message opened app: ${message.messageId}');
      _handleMessageTap(message);
    });

    // Handle app launched from notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      developer.log(
        'FCM: App launched from notification: ${initialMessage.messageId}',
      );
      _handleMessageTap(initialMessage);
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // Convert to AppNotification and add to local notifications
    final appNotification = _convertToAppNotification(message);
    // You would use the notification provider here to add the notification
    developer.log(
      'FCM: Converted to app notification: ${appNotification.title}',
    );
  }

  void _handleMessageTap(RemoteMessage message) {
    final data = message.data;

    if (data.containsKey('route')) {
      final route = data['route'] as String;
      developer.log('FCM: Navigating to: $route');
      // Handle navigation here
    }

    if (data.containsKey('type')) {
      final type = data['type'] as String;
      switch (type) {
        case 'low_stock':
          // Navigate to stock management
          break;
        case 'daily_summary':
          // Navigate to reports
          break;
        case 'new_sale':
          // Navigate to sales
          break;
      }
    }
  }

  AppNotification _convertToAppNotification(RemoteMessage message) {
    final type = _getNotificationTypeFromData(message.data);

    return AppNotification(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'Notification',
      message: message.notification?.body ?? '',
      type: type,
      timestamp: DateTime.now(),
      actionData: jsonEncode(message.data),
      priority: _getPriorityFromData(message.data),
    );
  }

  NotificationType _getNotificationTypeFromData(Map<String, dynamic> data) {
    final typeString = data['type'] as String?;
    switch (typeString) {
      case 'low_stock':
        return NotificationType.lowStock;
      case 'sales_target':
        return NotificationType.salesTarget;
      case 'stock_update':
        return NotificationType.stockUpdate;
      case 'new_product':
        return NotificationType.newProduct;
      case 'system':
        return NotificationType.systemUpdate;
      default:
        return NotificationType.systemUpdate;
    }
  }

  NotificationPriority _getPriorityFromData(Map<String, dynamic> data) {
    final priorityString = data['priority'] as String?;
    switch (priorityString) {
      case 'critical':
        return NotificationPriority.critical;
      case 'high':
        return NotificationPriority.high;
      case 'low':
        return NotificationPriority.low;
      default:
        return NotificationPriority.normal;
    }
  }

  // Token management
  Future<void> _saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    return _prefs.getString(_tokenKey);
  }

  // Topic subscriptions
  Future<void> _subscribeToTopics() async {
    try {
      await _messaging.subscribeToTopic('general');
      await _messaging.subscribeToTopic('stock_alerts');
      await _messaging.subscribeToTopic('sales_updates');
      developer.log('FCM: Subscribed to default topics');
    } catch (e) {
      developer.log('FCM: Error subscribing to topics: $e');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      developer.log('FCM: Subscribed to topic: $topic');
    } catch (e) {
      developer.log('FCM: Error subscribing to topic $topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      developer.log('FCM: Unsubscribed from topic: $topic');
    } catch (e) {
      developer.log('FCM: Error unsubscribing from topic $topic: $e');
    }
  }

  // Send notification data to server for broadcasting
  Future<void> sendLowStockAlert({
    required String productName,
    required int currentStock,
    required int minimumStock,
    required String shopName,
  }) async {
    // This would send data to your backend to trigger FCM notifications
    final data = {
      'type': 'low_stock',
      'priority': 'high',
      'product_name': productName,
      'current_stock': currentStock,
      'minimum_stock': minimumStock,
      'shop_name': shopName,
      'title': 'Low Stock Alert',
      'body': '$productName at $shopName is running low ($currentStock left)',
    };

    developer.log('FCM: Would send low stock alert: $data');
    // TODO: Send to backend service
  }

  Future<void> sendDailySummaryNotification({
    required double totalSales,
    required int transactionCount,
    required String shopName,
  }) async {
    final data = {
      'type': 'daily_summary',
      'priority': 'normal',
      'total_sales': totalSales,
      'transaction_count': transactionCount,
      'shop_name': shopName,
      'title': 'Daily Sales Summary',
      'body':
          '$shopName: \$${totalSales.toStringAsFixed(2)} from $transactionCount transactions',
    };

    developer.log('FCM: Would send daily summary: $data');
    // TODO: Send to backend service
  }

  Future<void> sendNewSaleNotification({
    required String customerName,
    required double amount,
    required String shopName,
  }) async {
    final data = {
      'type': 'new_sale',
      'priority': 'normal',
      'customer_name': customerName,
      'amount': amount,
      'shop_name': shopName,
      'title': 'New Sale',
      'body':
          '\$${amount.toStringAsFixed(2)} sale to $customerName at $shopName',
    };

    developer.log('FCM: Would send new sale notification: $data');
    // TODO: Send to backend service
  }
}

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  developer.log('FCM: Handling background message: ${message.messageId}');

  // You can perform background tasks here like:
  // - Update local database
  // - Schedule local notifications
  // - Sync data
}

// FCM Settings class
class FCMSettings {
  final bool enablePushNotifications;
  final bool enableStockAlerts;
  final bool enableSalesUpdates;
  final bool enableDailySummary;
  final TimeOfDay dailySummaryTime;
  final bool soundEnabled;
  final bool vibrationEnabled;

  FCMSettings({
    required this.enablePushNotifications,
    required this.enableStockAlerts,
    required this.enableSalesUpdates,
    required this.enableDailySummary,
    required this.dailySummaryTime,
    required this.soundEnabled,
    required this.vibrationEnabled,
  });

  factory FCMSettings.defaultSettings() {
    return FCMSettings(
      enablePushNotifications: true,
      enableStockAlerts: true,
      enableSalesUpdates: true,
      enableDailySummary: true,
      dailySummaryTime: const TimeOfDay(hour: 18, minute: 0),
      soundEnabled: true,
      vibrationEnabled: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enablePushNotifications': enablePushNotifications,
      'enableStockAlerts': enableStockAlerts,
      'enableSalesUpdates': enableSalesUpdates,
      'enableDailySummary': enableDailySummary,
      'dailySummaryHour': dailySummaryTime.hour,
      'dailySummaryMinute': dailySummaryTime.minute,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
    };
  }

  factory FCMSettings.fromJson(Map<String, dynamic> json) {
    return FCMSettings(
      enablePushNotifications: json['enablePushNotifications'] ?? true,
      enableStockAlerts: json['enableStockAlerts'] ?? true,
      enableSalesUpdates: json['enableSalesUpdates'] ?? true,
      enableDailySummary: json['enableDailySummary'] ?? true,
      dailySummaryTime: TimeOfDay(
        hour: json['dailySummaryHour'] ?? 18,
        minute: json['dailySummaryMinute'] ?? 0,
      ),
      soundEnabled: json['soundEnabled'] ?? true,
      vibrationEnabled: json['vibrationEnabled'] ?? true,
    );
  }
}
