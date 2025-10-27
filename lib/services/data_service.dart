import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../models/business_models.dart';

/// Data service for managing products, stock, and sales with local storage
class DataService {
  static const String _productsKey = 'products';
  static const String _stocksKey = 'stocks';
  static const String _salesKey = 'sales';
  static const String _shopsKey = 'shops';
  static const String _usersKey = 'users';
  static const String _transactionsKey = 'transactions';

  static DataService? _instance;
  DataService._internal();
  factory DataService() => _instance ??= DataService._internal();

  final _uuid = const Uuid();

  List<Product> _products = [];
  List<Stock> _stocks = [];
  List<Sale> _sales = [];
  List<Shop> _shops = [];
  List<User> _users = [];
  List<TransactionLog> _transactions = [];

  List<Product> get products => List.unmodifiable(_products);
  List<Stock> get stocks => List.unmodifiable(_stocks);
  List<Sale> get sales => List.unmodifiable(_sales);
  List<Shop> get shops => List.unmodifiable(_shops);
  List<User> get users => List.unmodifiable(_users);
  List<TransactionLog> get transactions => List.unmodifiable(_transactions);

  /// Initialize data service with sample data
  Future<void> initialize() async {
    await _loadData();

    // Initialize with sample data if empty
    if (_shops.isEmpty) {
      await _initializeSampleData();
    }
  }

  /// Load all data from local storage
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load shops
    final shopsJson = prefs.getString(_shopsKey);
    if (shopsJson != null) {
      final shopsList = json.decode(shopsJson) as List;
      _shops = shopsList.map((json) => Shop.fromJson(json)).toList();
    }

    // Load products
    final productsJson = prefs.getString(_productsKey);
    if (productsJson != null) {
      final productsList = json.decode(productsJson) as List;
      _products = productsList.map((json) => Product.fromJson(json)).toList();
    }

    // Load stocks
    final stocksJson = prefs.getString(_stocksKey);
    if (stocksJson != null) {
      final stocksList = json.decode(stocksJson) as List;
      _stocks = stocksList.map((json) => Stock.fromJson(json)).toList();
    }

    // Load sales
    final salesJson = prefs.getString(_salesKey);
    if (salesJson != null) {
      final salesList = json.decode(salesJson) as List;
      _sales = salesList.map((json) => Sale.fromJson(json)).toList();
    }

    // Load users
    final usersJson = prefs.getString(_usersKey);
    if (usersJson != null) {
      final usersList = json.decode(usersJson) as List;
      _users = usersList.map((json) => User.fromJson(json)).toList();
    }

    // Load transactions
    final transactionsJson = prefs.getString(_transactionsKey);
    if (transactionsJson != null) {
      final transactionsList = json.decode(transactionsJson) as List;
      _transactions = transactionsList
          .map((json) => TransactionLog.fromJson(json))
          .toList();
    }
  }

  /// Save data to local storage
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _shopsKey,
      json.encode(_shops.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(
      _productsKey,
      json.encode(_products.map((p) => p.toJson()).toList()),
    );
    await prefs.setString(
      _stocksKey,
      json.encode(_stocks.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(
      _salesKey,
      json.encode(_sales.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(
      _usersKey,
      json.encode(_users.map((u) => u.toJson()).toList()),
    );
    await prefs.setString(
      _transactionsKey,
      json.encode(_transactions.map((t) => t.toJson()).toList()),
    );
  }

  /// Initialize with sample data
  Future<void> _initializeSampleData() async {
    // Create shops
    _shops = ShopBranches.getDefaultShops();

    // Create sample products
    _products = [
      Product(
        id: _uuid.v4(),
        name: 'iPhone 15 Pro',
        category: ProductCategory.phone,
        price: 999.99,
        createdAt: DateTime.now(),
        brand: 'Apple',
        model: 'iPhone 15 Pro',
        reorderLevel: 5,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Samsung Galaxy S24',
        category: ProductCategory.phone,
        price: 899.99,
        createdAt: DateTime.now(),
        brand: 'Samsung',
        model: 'Galaxy S24',
        reorderLevel: 5,
      ),
      Product(
        id: _uuid.v4(),
        name: 'USB-C Charger',
        category: ProductCategory.charger,
        price: 29.99,
        createdAt: DateTime.now(),
        reorderLevel: 20,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Wireless Earbuds',
        category: ProductCategory.headphones,
        price: 79.99,
        createdAt: DateTime.now(),
        reorderLevel: 15,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Phone Case',
        category: ProductCategory.phoneCase,
        price: 19.99,
        createdAt: DateTime.now(),
        reorderLevel: 25,
      ),
    ];

    // Create initial stock for each product in each shop
    for (final product in _products) {
      for (final shop in _shops) {
        final stock = Stock(
          id: _uuid.v4(),
          productId: product.id,
          shopId: shop.id,
          quantity: 10 + (shop.id.hashCode % 20), // Random initial stock
          lastUpdated: DateTime.now(),
          updatedBy: 'system',
        );
        _stocks.add(stock);
      }
    }

    // Create sample users
    _users = [
      User(
        id: _uuid.v4(),
        name: 'Admin User',
        email: 'admin@flyingmarket.com',
        role: UserRole.admin,
        createdAt: DateTime.now(),
      ),
      User(
        id: _uuid.v4(),
        name: 'John Worker',
        email: 'john@flyingmarket.com',
        role: UserRole.worker,
        shopId: _shops.isNotEmpty ? _shops[0].id : null,
        createdAt: DateTime.now(),
      ),
      User(
        id: _uuid.v4(),
        name: 'Sarah Worker',
        email: 'sarah@flyingmarket.com',
        role: UserRole.worker,
        shopId: _shops.length > 1 ? _shops[1].id : null,
        createdAt: DateTime.now(),
      ),
    ];

    await _saveData();
  }

  // PRODUCT OPERATIONS
  Future<void> addProduct(Product product) async {
    _products.add(product);

    // Create initial stock entries for all shops
    for (final shop in _shops) {
      final stock = Stock(
        id: _uuid.v4(),
        productId: product.id,
        shopId: shop.id,
        quantity: 0,
        lastUpdated: DateTime.now(),
        updatedBy: 'admin',
      );
      _stocks.add(stock);
    }

    await _saveData();
  }

  Future<void> updateProduct(Product product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      await _saveData();
    }
  }

  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
    _stocks.removeWhere((s) => s.productId == productId);
    await _saveData();
  }

  // SHOP OPERATIONS
  Future<void> addShop(Shop shop) async {
    _shops.add(shop);
    await _saveData();
  }

  Future<void> updateShop(Shop shop) async {
    final index = _shops.indexWhere((s) => s.id == shop.id);
    if (index != -1) {
      _shops[index] = shop;
      await _saveData();
    }
  }

  Future<void> deleteShop(String shopId) async {
    _shops.removeWhere((s) => s.id == shopId);
    // Also remove stock entries for this shop
    _stocks.removeWhere((s) => s.shopId == shopId);
    await _saveData();
  }

  // USER OPERATIONS
  Future<void> addUser(User user) async {
    _users.add(user);
    await _saveData();
  }

  Future<void> updateUser(User user) async {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
      await _saveData();
    }
  }

  Future<void> deleteUser(String userId) async {
    _users.removeWhere((u) => u.id == userId);
    await _saveData();
  }

  List<User> getUsersByShop(String shopId) {
    return _users.where((u) => u.shopId == shopId).toList();
  }

  List<User> getWorkers() {
    return _users.where((u) => u.role == UserRole.worker).toList();
  }

  User? getUserById(String userId) {
    try {
      return _users.firstWhere((u) => u.id == userId);
    } catch (e) {
      return null;
    }
  }

  // STOCK OPERATIONS
  Future<void> updateStock(
    String productId,
    String shopId,
    int adjustment,
  ) async {
    final index = _stocks.indexWhere(
      (s) => s.productId == productId && s.shopId == shopId,
    );
    if (index != -1) {
      final currentStock = _stocks[index];
      final newQuantity = currentStock.quantity + adjustment;
      _stocks[index] = currentStock.copyWith(
        quantity: newQuantity.clamp(0, 999999),
        lastUpdated: DateTime.now(),
      );
      await _saveData();
    }
  }

  Future<void> createStock(Stock stock) async {
    _stocks.add(stock);
    await _saveData();
  }

  Stock? getStockForProduct(String productId, String shopId) {
    try {
      return _stocks.firstWhere(
        (s) => s.productId == productId && s.shopId == shopId,
      );
    } catch (e) {
      return null;
    }
  }

  List<Stock> getStockByShop(String shopId) {
    return _stocks.where((s) => s.shopId == shopId).toList();
  }

  List<Stock> getLowStockItems() {
    final lowStockItems = <Stock>[];
    for (final stock in _stocks) {
      final product = _products.firstWhere((p) => p.id == stock.productId);
      if (stock.isLowStock(product.reorderLevel)) {
        lowStockItems.add(stock);
      }
    }
    return lowStockItems;
  }

  // TRANSACTION OPERATIONS
  Future<void> createTransaction(TransactionLog transaction) async {
    _transactions.add(transaction);
    await _saveData();
  }

  // SALE OPERATIONS
  Future<bool> recordSale(Sale sale) async {
    // Check if there's enough stock
    final stock = _stocks.firstWhere(
      (s) => s.productId == sale.productId && s.shopId == sale.shopId,
    );

    if (stock.availableQuantity >= sale.quantitySold) {
      // Record the sale
      _sales.add(sale);

      // Update stock quantity
      await updateStock(sale.productId, sale.shopId, -sale.quantitySold);

      return true;
    }
    return false; // Insufficient stock
  }

  List<Sale> getSalesByShop(String shopId) {
    return _sales.where((s) => s.shopId == shopId).toList();
  }

  List<Sale> getSalesByDateRange(DateTime start, DateTime end) {
    return _sales
        .where((s) => s.saleDate.isAfter(start) && s.saleDate.isBefore(end))
        .toList();
  }

  // ANALYTICS
  double getTotalSalesAmount({
    String? shopId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    var salesData = _sales.asMap().values;

    if (shopId != null) {
      salesData = salesData.where((s) => s.shopId == shopId);
    }

    if (startDate != null) {
      salesData = salesData.where((s) => s.saleDate.isAfter(startDate));
    }

    if (endDate != null) {
      salesData = salesData.where((s) => s.saleDate.isBefore(endDate));
    }

    return salesData.fold(0.0, (sum, sale) => sum + sale.totalPrice);
  }

  int getTotalItemsSold({
    String? shopId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    var salesData = _sales.asMap().values;

    if (shopId != null) {
      salesData = salesData.where((s) => s.shopId == shopId);
    }

    if (startDate != null) {
      salesData = salesData.where((s) => s.saleDate.isAfter(startDate));
    }

    if (endDate != null) {
      salesData = salesData.where((s) => s.saleDate.isBefore(endDate));
    }

    return salesData.fold(0, (sum, sale) => sum + sale.quantitySold);
  }

  /// Get shop by ID
  Shop? getShopById(String shopId) {
    try {
      return _shops.firstWhere((s) => s.id == shopId);
    } catch (e) {
      return null;
    }
  }

  /// Get product by ID
  Product? getProductById(String productId) {
    try {
      return _products.firstWhere((p) => p.id == productId);
    } catch (e) {
      return null;
    }
  }
}
