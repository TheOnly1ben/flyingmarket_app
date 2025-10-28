import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../services/firebase_auth_service.dart';
import '../services/firestore_data_service.dart';
import '../services/cloud_notification_service.dart';
import '../models/business_models.dart';

// ==================== FIREBASE PROVIDERS ====================

// Firebase Auth Service Provider
final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});

// Firestore Data Service Provider
final firestoreDataServiceProvider = Provider<FirestoreDataService>((ref) {
  return FirestoreDataService();
});

// Current Firebase User Stream
final firebaseUserProvider = StreamProvider<firebase_auth.User?>((ref) {
  final authService = ref.watch(firebaseAuthServiceProvider);
  return authService.authStateChanges;
});

// Current App User Provider (with role and shop data)
final currentUserProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(firebaseAuthServiceProvider);
  return authService.userDataStream;
});

// User Login Provider
final userLoginProvider =
    StateNotifierProvider<UserLoginNotifier, AsyncValue<User?>>((ref) {
      return UserLoginNotifier(ref.read(firebaseAuthServiceProvider));
    });

class UserLoginNotifier extends StateNotifier<AsyncValue<User?>> {
  final FirebaseAuthService _authService;

  UserLoginNotifier(this._authService) : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (user != null) {
        await _authService.updateLastLogin();
        state = AsyncValue.data(user);
      } else {
        state = AsyncValue.error('Invalid credentials', StackTrace.current);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    state = const AsyncValue.data(null);
  }
}

// ==================== REAL-TIME DATA PROVIDERS ====================

// Shops Stream Provider
final shopsStreamProvider = StreamProvider<List<Shop>>((ref) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getShopsStream();
});

// Products Stream Provider
final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getProductsStream();
});

// All Stocks Stream Provider (for admins)
final allStocksStreamProvider = StreamProvider<List<Stock>>((ref) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getAllStocksStream();
});

// Shop-specific Stocks Stream Provider (for workers)
final shopStocksStreamProvider = StreamProvider.family<List<Stock>, String>((
  ref,
  shopId,
) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getStocksByShopStream(shopId);
});

// All Sales Stream Provider (for admins)
final allSalesStreamProvider = StreamProvider<List<Sale>>((ref) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getAllSalesStream();
});

// Shop-specific Sales Stream Provider (for workers)
final shopSalesStreamProvider = StreamProvider.family<List<Sale>, String>((
  ref,
  shopId,
) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getSalesByShopStream(shopId);
});

// Users Stream Provider
final usersStreamProvider = StreamProvider<List<User>>((ref) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getUsersStream();
});

// Shop Users Stream Provider
final shopUsersStreamProvider = StreamProvider.family<List<User>, String>((
  ref,
  shopId,
) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  return firestoreService.getUsersByShopStream(shopId);
});

// ==================== ACTION PROVIDERS ====================

// Shop Actions Provider
final shopActionsProvider = Provider<ShopActions>((ref) {
  return ShopActions(ref.read(firestoreDataServiceProvider));
});

class ShopActions {
  final FirestoreDataService _firestoreService;

  ShopActions(this._firestoreService);

  Future<void> addShop(Shop shop) async {
    await _firestoreService.addShop(shop);
  }

  Future<void> updateShop(Shop shop) async {
    await _firestoreService.updateShop(shop);
  }

  Future<void> deleteShop(String shopId) async {
    await _firestoreService.deleteShop(shopId);
  }
}

// Product Actions Provider
final productActionsProvider = Provider<ProductActions>((ref) {
  return ProductActions(ref.read(firestoreDataServiceProvider));
});

class ProductActions {
  final FirestoreDataService _firestoreService;

  ProductActions(this._firestoreService);

  Future<void> addProduct(Product product) async {
    await _firestoreService.addProduct(product);
  }

  Future<void> updateProduct(Product product) async {
    await _firestoreService.updateProduct(product);
  }
}

// Stock Actions Provider
final stockActionsProvider = Provider<StockActions>((ref) {
  return StockActions(ref.read(firestoreDataServiceProvider));
});

class StockActions {
  final FirestoreDataService _firestoreService;

  StockActions(this._firestoreService);

  Future<void> updateStock(
    String productId,
    String shopId,
    int adjustment,
  ) async {
    await _firestoreService.updateStock(productId, shopId, adjustment);
  }
}

// Sales Actions Provider
final salesActionsProvider = Provider<SalesActions>((ref) {
  return SalesActions(ref.read(firestoreDataServiceProvider));
});

class SalesActions {
  final FirestoreDataService _firestoreService;

  SalesActions(this._firestoreService);

  Future<bool> recordSale(Sale sale) async {
    return await _firestoreService.recordSale(sale);
  }
}

// ==================== ANALYTICS PROVIDERS ====================

// Real-time Analytics Provider
final analyticsProvider = Provider<FirebaseAnalyticsProvider>((ref) {
  return FirebaseAnalyticsProvider(ref.read(firestoreDataServiceProvider));
});

class FirebaseAnalyticsProvider {
  final FirestoreDataService _firestoreService;

  FirebaseAnalyticsProvider(this._firestoreService);

  Future<Map<String, dynamic>> getSalesAnalytics({
    String? shopId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await _firestoreService.getSalesAnalytics(
      shopId: shopId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<Map<String, dynamic>> getTodaysAnalytics({String? shopId}) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return await getSalesAnalytics(
      shopId: shopId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }
}

// Today's Analytics Stream Provider
final todaysAnalyticsProvider =
    StreamProvider.family<Map<String, dynamic>, String?>((ref, shopId) {
      final analyticsProvider = ref.watch(analyticsProvider);

      // Create a stream that updates every minute during business hours
      return Stream.periodic(const Duration(minutes: 1), (count) async {
        return await analyticsProvider.getTodaysAnalytics(shopId: shopId);
      }).asyncMap((future) => future);
    });

// ==================== NOTIFICATION PROVIDERS ====================

// Cloud Notification Service Provider
final cloudNotificationServiceProvider = Provider<CloudNotificationService>((
  ref,
) {
  final service = CloudNotificationService();
  // Disable development mode for production
  CloudNotificationService.setDevelopmentMode(false);
  return service;
});

// Notification Setup Provider (called after login)
final notificationSetupProvider = FutureProvider<void>((ref) async {
  final notificationService = ref.watch(cloudNotificationServiceProvider);
  final userAsync = ref.watch(currentUserProvider);

  return userAsync.when(
    data: (user) async {
      if (user != null) {
        await notificationService.initialize();
        // Convert User to AppUser for compatibility
        final appUser = AppUser(
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role,
          shopId: user.shopId,
        );
        await notificationService.setupRoleBasedSubscriptions(appUser);
      }
    },
    loading: () async {},
    error: (error, stack) async {
      print('❌ Notification setup error: $error');
    },
  );
});

// ==================== DATA MIGRATION PROVIDER ====================

// Data Migration Provider (one-time use)
final dataMigrationProvider = FutureProvider<void>((ref) async {
  final firestoreService = ref.watch(firestoreDataServiceProvider);
  final authService = ref.watch(firebaseAuthServiceProvider);

  // Migrate authentication users first
  await authService.migrateExistingUsers();

  // TODO: Add logic to migrate local data if it exists
  // This would typically check if Firestore is empty and if local data exists
  // await firestoreService.migrateLocalDataToFirestore(...);

  print('✅ Migration completed');
});

// ==================== CONNECTION STATUS PROVIDER ====================

// Firestore Connection Status Provider
final connectionStatusProvider = StreamProvider<bool>((ref) {
  final firestoreService = ref.watch(firestoreDataServiceProvider);

  // Check connection status every 30 seconds
  return Stream.periodic(const Duration(seconds: 30), (count) async {
    return await firestoreService.isConnected();
  }).asyncMap((future) => future);
});

// ==================== DASHBOARD DATA PROVIDER ====================

// Real-time Dashboard Data Provider
final firebaseDashboardDataProvider = StreamProvider<DashboardData>((ref) {
  final userAsync = ref.watch(currentUserProvider);

  return userAsync.when(
    data: (user) {
      if (user == null) {
        return Stream.value(DashboardData.empty());
      }

      final isWorker = user.role == UserRole.worker;
      final shopId = isWorker ? user.shopId : null;

      // Combine multiple streams for real-time dashboard
      final salesStream = shopId != null
          ? ref.watch(shopSalesStreamProvider(shopId))
          : ref.watch(allSalesStreamProvider);

      final stocksStream = shopId != null
          ? ref.watch(shopStocksStreamProvider(shopId))
          : ref.watch(allStocksStreamProvider);

      final shopsStream = ref.watch(shopsStreamProvider);

      return salesStream.when(
        data: (sales) => stocksStream.when(
          data: (stocks) => shopsStream.when(
            data: (shops) {
              // Calculate today's data
              final today = DateTime.now();
              final startOfDay = DateTime(today.year, today.month, today.day);

              final todaysSales = sales.where((sale) {
                return sale.createdAt.isAfter(startOfDay);
              }).toList();

              final todaysSalesAmount = todaysSales.fold<double>(
                0,
                (sum, sale) => sum + sale.totalAmount,
              );

              final todaysItems = todaysSales.fold<int>(
                0,
                (sum, sale) => sum + sale.quantitySold,
              );

              final lowStockItems = stocks.where((stock) {
                // Assuming minStockLevel is 10 if not specified
                return stock.availableQuantity < 10;
              }).length;

              return Stream.value(
                DashboardData(
                  todaysSales: todaysSalesAmount,
                  todaysItems: todaysItems,
                  lowStockCount: lowStockItems,
                  totalShops: shops.length,
                  salesByShop: {}, // TODO: Calculate from sales data
                  salesByCategory:
                      {}, // TODO: Calculate from sales/products data
                ),
              );
            },
            loading: () => Stream.value(DashboardData.loading()),
            error: (error, stack) => Stream.value(DashboardData.error()),
          ),
          loading: () => Stream.value(DashboardData.loading()),
          error: (error, stack) => Stream.value(DashboardData.error()),
        ),
        loading: () => Stream.value(DashboardData.loading()),
        error: (error, stack) => Stream.value(DashboardData.error()),
      );
    },
    loading: () => Stream.value(DashboardData.loading()),
    error: (error, stack) => Stream.value(DashboardData.error()),
  );
});

// Helper class for dashboard data
class DashboardData {
  final double todaysSales;
  final int todaysItems;
  final int lowStockCount;
  final int totalShops;
  final Map<String, double> salesByShop;
  final Map<ProductCategory, int> salesByCategory;
  final bool isLoading;
  final bool hasError;

  DashboardData({
    required this.todaysSales,
    required this.todaysItems,
    required this.lowStockCount,
    required this.totalShops,
    required this.salesByShop,
    required this.salesByCategory,
    this.isLoading = false,
    this.hasError = false,
  });

  factory DashboardData.loading() => DashboardData(
    todaysSales: 0,
    todaysItems: 0,
    lowStockCount: 0,
    totalShops: 0,
    salesByShop: {},
    salesByCategory: {},
    isLoading: true,
  );

  factory DashboardData.error() => DashboardData(
    todaysSales: 0,
    todaysItems: 0,
    lowStockCount: 0,
    totalShops: 0,
    salesByShop: {},
    salesByCategory: {},
    hasError: true,
  );

  factory DashboardData.empty() => DashboardData(
    todaysSales: 0,
    todaysItems: 0,
    lowStockCount: 0,
    totalShops: 0,
    salesByShop: {},
    salesByCategory: {},
  );
}

// AppUser class for notification compatibility
class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? shopId;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.shopId,
  });
}
