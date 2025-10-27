import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/simple_auth_service.dart';
import '../services/data_service.dart';
import '../models/business_models.dart';

// AUTH PROVIDERS
final authServiceProvider = Provider<SimpleAuthService>((ref) {
  return SimpleAuthService();
});

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, User?>((
  ref,
) {
  return CurrentUserNotifier(ref.read(authServiceProvider));
});

class CurrentUserNotifier extends StateNotifier<User?> {
  final SimpleAuthService _authService;

  CurrentUserNotifier(this._authService) : super(null) {
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _authService.getCurrentUser();
    state = user;
  }

  Future<bool> login(String email, String password) async {
    final user = await _authService.authenticate(email, password);
    if (user != null) {
      state = user;
      return true;
    }
    return false;
  }

  Future<void> setUser(User user) async {
    state = user;
  }

  Future<void> logout() async {
    await _authService.logout();
    state = null;
  }
}

// DATA SERVICE PROVIDERS
final dataServiceProvider = Provider<DataService>((ref) {
  return DataService();
});

final dataInitializationProvider = FutureProvider<void>((ref) async {
  final dataService = ref.read(dataServiceProvider);
  await dataService.initialize();
});

// SHOP PROVIDERS
final shopsProvider = StateNotifierProvider<ShopsNotifier, List<Shop>>((ref) {
  return ShopsNotifier(ref.read(dataServiceProvider));
});

class ShopsNotifier extends StateNotifier<List<Shop>> {
  final DataService _dataService;

  ShopsNotifier(this._dataService) : super([]) {
    _loadShops();
  }

  void _loadShops() {
    state = _dataService.shops;
  }

  // Force reload shops from data service
  void reloadShops() {
    _loadShops();
  }

  Future<void> addShop(Shop shop) async {
    await _dataService.addShop(shop);
    _loadShops();
  }

  Future<void> updateShop(Shop shop) async {
    await _dataService.updateShop(shop);
    _loadShops();
  }

  Future<void> deleteShop(String shopId) async {
    await _dataService.deleteShop(shopId);
    _loadShops();
  }

  Shop? getShopById(String shopId) {
    return _dataService.getShopById(shopId);
  }
}

// USER PROVIDERS
final usersProvider = StateNotifierProvider<UsersNotifier, List<User>>((ref) {
  return UsersNotifier(ref.read(dataServiceProvider));
});

class UsersNotifier extends StateNotifier<List<User>> {
  final DataService _dataService;

  UsersNotifier(this._dataService) : super([]) {
    _loadUsers();
  }

  void _loadUsers() {
    state = _dataService.users;
  }

  Future<void> addUser(User user) async {
    await _dataService.addUser(user);
    _loadUsers();
  }

  Future<void> updateUser(User user) async {
    await _dataService.updateUser(user);
    _loadUsers();
  }

  Future<void> deleteUser(String userId) async {
    await _dataService.deleteUser(userId);
    _loadUsers();
  }

  List<User> getUsersByShop(String shopId) {
    return _dataService.getUsersByShop(shopId);
  }

  List<User> getWorkers() {
    return _dataService.getWorkers();
  }

  User? getUserById(String userId) {
    return _dataService.getUserById(userId);
  }
}

// PRODUCT PROVIDERS
final productsProvider = StateNotifierProvider<ProductsNotifier, List<Product>>(
  (ref) {
    return ProductsNotifier(ref.read(dataServiceProvider));
  },
);

class ProductsNotifier extends StateNotifier<List<Product>> {
  final DataService _dataService;

  ProductsNotifier(this._dataService) : super([]) {
    _loadProducts();
  }

  void _loadProducts() {
    state = _dataService.products;
  }

  Future<void> addProduct(Product product) async {
    await _dataService.addProduct(product);
    _loadProducts();
  }

  Future<void> updateProduct(Product product) async {
    await _dataService.updateProduct(product);
    _loadProducts();
  }

  Future<void> deleteProduct(String productId) async {
    await _dataService.deleteProduct(productId);
    _loadProducts();
  }

  Product? getProductById(String productId) {
    return _dataService.getProductById(productId);
  }

  List<Product> getProductsByCategory(ProductCategory category) {
    return state.where((p) => p.category == category).toList();
  }
}

// STOCK PROVIDERS
final stocksProvider = StateNotifierProvider<StocksNotifier, List<Stock>>((
  ref,
) {
  return StocksNotifier(ref.read(dataServiceProvider));
});

// Alias for consistency with new code
final stockProvider = stocksProvider;

class StocksNotifier extends StateNotifier<List<Stock>> {
  final DataService _dataService;

  StocksNotifier(this._dataService) : super([]) {
    _loadStocks();
  }

  void _loadStocks() {
    state = _dataService.stocks;
  }

  Future<void> updateStock(
    String productId,
    String shopId,
    int adjustment,
  ) async {
    await _dataService.updateStock(productId, shopId, adjustment);
    _loadStocks();
  }

  Future<void> createStock(Stock stock) async {
    await _dataService.createStock(stock);
    _loadStocks();
  }

  Stock? getStockForProduct(String productId, String shopId) {
    return _dataService.getStockForProduct(productId, shopId);
  }

  List<Stock> getStockByShop(String shopId) {
    return _dataService.getStockByShop(shopId);
  }

  List<Stock> getLowStockItems() {
    return _dataService.getLowStockItems();
  }

  int getProductStockInShop(String productId, String shopId) {
    final stock = state
        .where((s) => s.productId == productId && s.shopId == shopId)
        .firstOrNull;
    return stock?.availableQuantity ?? 0;
  }
}

// SALES PROVIDERS
final salesProvider = StateNotifierProvider<SalesNotifier, List<Sale>>((ref) {
  return SalesNotifier(ref.read(dataServiceProvider));
});

class SalesNotifier extends StateNotifier<List<Sale>> {
  final DataService _dataService;

  SalesNotifier(this._dataService) : super([]) {
    _loadSales();
  }

  void _loadSales() {
    state = _dataService.sales;
  }

  Future<bool> recordSale(Sale sale) async {
    final success = await _dataService.recordSale(sale);
    if (success) {
      _loadSales();
    }
    return success;
  }

  List<Sale> getSalesByShop(String shopId) {
    return _dataService.getSalesByShop(shopId);
  }

  List<Sale> getSalesByDateRange(DateTime start, DateTime end) {
    return _dataService.getSalesByDateRange(start, end);
  }

  List<Sale> getTodaysSales({String? shopId}) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    var sales = getSalesByDateRange(startOfDay, endOfDay);

    if (shopId != null) {
      sales = sales.where((s) => s.shopId == shopId).toList();
    }

    return sales;
  }
}

// TRANSACTION PROVIDERS
final transactionProvider =
    StateNotifierProvider<TransactionNotifier, List<TransactionLog>>((ref) {
      return TransactionNotifier(ref.read(dataServiceProvider));
    });

class TransactionNotifier extends StateNotifier<List<TransactionLog>> {
  final DataService _dataService;

  TransactionNotifier(this._dataService) : super([]) {
    _loadTransactions();
  }

  void _loadTransactions() {
    state = _dataService.transactions;
  }

  Future<void> createTransaction(TransactionLog transaction) async {
    await _dataService.createTransaction(transaction);
    _loadTransactions();
  }
}

// ANALYTICS PROVIDERS
final analyticsProvider = Provider<AnalyticsProvider>((ref) {
  return AnalyticsProvider(ref.read(dataServiceProvider));
});

class AnalyticsProvider {
  final DataService _dataService;

  AnalyticsProvider(this._dataService);

  double getTotalSalesAmount({
    String? shopId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _dataService.getTotalSalesAmount(
      shopId: shopId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  int getTotalItemsSold({
    String? shopId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _dataService.getTotalItemsSold(
      shopId: shopId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  double getTodaysSalesAmount({String? shopId}) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return getTotalSalesAmount(
      shopId: shopId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  int getTodaysItemsSold({String? shopId}) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return getTotalItemsSold(
      shopId: shopId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  Map<String, double> getSalesByShop() {
    final salesByShop = <String, double>{};
    final shops = _dataService.shops;

    for (final shop in shops) {
      final amount = getTotalSalesAmount(shopId: shop.id);
      salesByShop[shop.name] = amount;
    }

    return salesByShop;
  }

  Map<ProductCategory, int> getSalesByCategory() {
    final salesByCategory = <ProductCategory, int>{};
    final sales = _dataService.sales;
    final products = _dataService.products;

    for (final sale in sales) {
      final product = products.where((p) => p.id == sale.productId).firstOrNull;
      if (product != null) {
        salesByCategory[product.category] =
            (salesByCategory[product.category] ?? 0) + sale.quantitySold;
      }
    }

    return salesByCategory;
  }
}

// DASHBOARD DATA PROVIDER
final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  final analytics = ref.read(analyticsProvider);
  final stocksNotifier = ref.read(stocksProvider.notifier);
  final currentUser = ref.read(currentUserProvider);

  return DashboardData(
    todaysSales: analytics.getTodaysSalesAmount(
      shopId: currentUser?.role == UserRole.worker ? currentUser?.shopId : null,
    ),
    todaysItems: analytics.getTodaysItemsSold(
      shopId: currentUser?.role == UserRole.worker ? currentUser?.shopId : null,
    ),
    lowStockCount: stocksNotifier.getLowStockItems().length,
    totalShops: ref.read(shopsProvider).length,
    salesByShop: analytics.getSalesByShop(),
    salesByCategory: analytics.getSalesByCategory(),
  );
});

class DashboardData {
  final double todaysSales;
  final int todaysItems;
  final int lowStockCount;
  final int totalShops;
  final Map<String, double> salesByShop;
  final Map<ProductCategory, int> salesByCategory;

  DashboardData({
    required this.todaysSales,
    required this.todaysItems,
    required this.lowStockCount,
    required this.totalShops,
    required this.salesByShop,
    required this.salesByCategory,
  });
}
