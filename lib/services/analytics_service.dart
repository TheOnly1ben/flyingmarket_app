import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/business_models.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Development mode flag
  static bool _developmentMode = false;

  static void setDevelopmentMode(bool enabled) {
    _developmentMode = enabled;
  }

  // Get sales analytics for a specific period
  Future<SalesAnalytics> getSalesAnalytics({
    required DateTime startDate,
    required DateTime endDate,
    String? shopId,
  }) async {
    if (_developmentMode) {
      return _getMockSalesAnalytics();
    }

    try {
      Query query = _firestore
          .collection('sales')
          .where('saleDate', isGreaterThanOrEqualTo: startDate)
          .where('saleDate', isLessThanOrEqualTo: endDate);

      if (shopId != null) {
        query = query.where('shopId', isEqualTo: shopId);
      }

      final querySnapshot = await query.get();
      final sales = querySnapshot.docs
          .map((doc) => Sale.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

      return _calculateSalesAnalytics(sales);
    } catch (e) {
      throw Exception('Failed to get sales analytics: $e');
    }
  }

  // Get sales by branch
  Future<List<BranchSalesData>> getSalesByBranch({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (_developmentMode) {
      return _getMockBranchSales();
    }

    try {
      final sales = await _firestore
          .collection('sales')
          .where('saleDate', isGreaterThanOrEqualTo: startDate)
          .where('saleDate', isLessThanOrEqualTo: endDate)
          .get();

      final branchSales = <String, double>{};
      for (final doc in sales.docs) {
        final sale = Sale.fromJson(doc.data());
        branchSales[sale.shopId] =
            (branchSales[sale.shopId] ?? 0) + sale.totalPrice;
      }

      return branchSales.entries
          .map((entry) => BranchSalesData(entry.key, entry.value))
          .toList();
    } catch (e) {
      throw Exception('Failed to get branch sales: $e');
    }
  }

  // Get inventory analytics
  Future<InventoryAnalytics> getInventoryAnalytics() async {
    if (_developmentMode) {
      return _getMockInventoryAnalytics();
    }

    try {
      final stockSnapshot = await _firestore.collection('stock').get();
      final stocks = stockSnapshot.docs
          .map((doc) => Stock.fromJson(doc.data()))
          .toList();

      final productsSnapshot = await _firestore.collection('products').get();
      final products = productsSnapshot.docs
          .map((doc) => Product.fromJson(doc.data()))
          .toList();

      return _calculateInventoryAnalytics(stocks, products);
    } catch (e) {
      throw Exception('Failed to get inventory analytics: $e');
    }
  }

  // Get top selling products
  Future<List<TopProductData>> getTopSellingProducts({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 10,
  }) async {
    if (_developmentMode) {
      return _getMockTopProducts();
    }

    try {
      final sales = await _firestore
          .collection('sales')
          .where('saleDate', isGreaterThanOrEqualTo: startDate)
          .where('saleDate', isLessThanOrEqualTo: endDate)
          .get();

      final productSales = <String, TopProductData>{};

      for (final doc in sales.docs) {
        final sale = Sale.fromJson(doc.data());
        final existing = productSales[sale.productId];

        if (existing != null) {
          productSales[sale.productId] = TopProductData(
            productId: sale.productId,
            productName: existing.productName,
            quantitySold: existing.quantitySold + sale.quantitySold,
            totalRevenue: existing.totalRevenue + sale.totalPrice,
          );
        } else {
          // Get product name from products collection
          final productDoc = await _firestore
              .collection('products')
              .doc(sale.productId)
              .get();
          final productName = productDoc.exists
              ? Product.fromJson(productDoc.data()!).name
              : 'Unknown Product';

          productSales[sale.productId] = TopProductData(
            productId: sale.productId,
            productName: productName,
            quantitySold: sale.quantitySold,
            totalRevenue: sale.totalPrice,
          );
        }
      }

      final sortedProducts = productSales.values.toList()
        ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

      return sortedProducts.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to get top selling products: $e');
    }
  }

  // Get low stock items
  Future<List<LowStockItem>> getLowStockItems() async {
    if (_developmentMode) {
      return _getMockLowStockItems();
    }

    try {
      final stockSnapshot = await _firestore.collection('stock').get();
      final productsSnapshot = await _firestore.collection('products').get();

      final stocks = stockSnapshot.docs
          .map((doc) => Stock.fromJson(doc.data()))
          .toList();

      final products = {
        for (var doc in productsSnapshot.docs)
          doc.id: Product.fromJson(doc.data()),
      };

      final lowStockItems = <LowStockItem>[];

      for (final stock in stocks) {
        final product = products[stock.productId];
        if (product != null && stock.quantity <= product.reorderLevel) {
          lowStockItems.add(
            LowStockItem(
              productId: product.id,
              productName: product.name,
              currentStock: stock.quantity,
              reorderLevel: product.reorderLevel,
              shopId: stock.shopId,
            ),
          );
        }
      }

      return lowStockItems;
    } catch (e) {
      throw Exception('Failed to get low stock items: $e');
    }
  }

  // Helper methods for calculations
  SalesAnalytics _calculateSalesAnalytics(List<Sale> sales) {
    final totalSales = sales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalPrice,
    );
    final totalTransactions = sales.length;
    final averageOrderValue = totalTransactions > 0
        ? totalSales / totalTransactions
        : 0.0;

    return SalesAnalytics(
      totalSales: totalSales,
      totalTransactions: totalTransactions,
      averageOrderValue: averageOrderValue,
      growthRate:
          15.3, // Mock growth rate - would calculate from historical data
    );
  }

  InventoryAnalytics _calculateInventoryAnalytics(
    List<Stock> stocks,
    List<Product> products,
  ) {
    final totalItems = stocks.fold<int>(
      0,
      (sum, stock) => sum + stock.quantity,
    );
    final lowStockCount = stocks.where((stock) {
      final product = products.firstWhere(
        (p) => p.id == stock.productId,
        orElse: () => Product(
          id: '',
          name: '',
          category: ProductCategory.other,
          price: 0,
          createdAt: DateTime.now(),
        ),
      );
      return stock.quantity <= product.reorderLevel;
    }).length;

    final totalValue = stocks.fold<double>(0, (sum, stock) {
      final product = products.firstWhere(
        (p) => p.id == stock.productId,
        orElse: () => Product(
          id: '',
          name: '',
          category: ProductCategory.other,
          price: 0,
          createdAt: DateTime.now(),
        ),
      );
      return sum + (stock.quantity * product.price);
    });

    return InventoryAnalytics(
      totalItems: totalItems,
      lowStockCount: lowStockCount,
      turnoverRate: 2.3, // Mock turnover rate
      totalValue: totalValue,
    );
  }

  // Mock data methods for development mode
  SalesAnalytics _getMockSalesAnalytics() {
    return const SalesAnalytics(
      totalSales: 12500000,
      totalTransactions: 342,
      averageOrderValue: 36549,
      growthRate: 15.3,
    );
  }

  List<BranchSalesData> _getMockBranchSales() {
    return [
      BranchSalesData('Tarangire', 2100000),
      BranchSalesData('Serengeti', 1800000),
      BranchSalesData('Kilimanjaro', 2300000),
      BranchSalesData('Dodoma', 1500000),
      BranchSalesData('Mwenge', 2700000),
      BranchSalesData('Congo', 2100000),
    ];
  }

  InventoryAnalytics _getMockInventoryAnalytics() {
    return const InventoryAnalytics(
      totalItems: 1247,
      lowStockCount: 23,
      turnoverRate: 2.3,
      totalValue: 8200000,
    );
  }

  List<TopProductData> _getMockTopProducts() {
    return [
      const TopProductData(
        productId: 'p1',
        productName: 'Samsung Galaxy A54',
        quantitySold: 45,
        totalRevenue: 5400000,
      ),
      const TopProductData(
        productId: 'p2',
        productName: 'iPhone 13',
        quantitySold: 32,
        totalRevenue: 4800000,
      ),
      const TopProductData(
        productId: 'p3',
        productName: 'Tecno Spark 10',
        quantitySold: 67,
        totalRevenue: 3200000,
      ),
      const TopProductData(
        productId: 'p4',
        productName: 'Fast Charger USB-C',
        quantitySold: 123,
        totalRevenue: 2100000,
      ),
    ];
  }

  List<LowStockItem> _getMockLowStockItems() {
    return [
      const LowStockItem(
        productId: 'p5',
        productName: 'iPhone Lightning Cable',
        currentStock: 3,
        reorderLevel: 10,
        shopId: 'tarangire',
      ),
      const LowStockItem(
        productId: 'p6',
        productName: 'Samsung Fast Charger',
        currentStock: 5,
        reorderLevel: 15,
        shopId: 'serengeti',
      ),
      const LowStockItem(
        productId: 'p7',
        productName: 'Bluetooth Headphones',
        currentStock: 2,
        reorderLevel: 8,
        shopId: 'kilimanjaro',
      ),
    ];
  }

  // Record a sale for analytics tracking
  void recordSale(TransactionLog transaction) {
    // For now, this is a simple method that could be extended
    // to perform additional analytics tracking like:
    // - Updating real-time analytics
    // - Triggering analytics events
    // - Logging for business intelligence

    // In development mode, we could add the sale to mock data
    if (_developmentMode) {
      // Could add logic here to update mock analytics data
      print('Recording sale for analytics: ${transaction.id}');
    } else {
      // In production, this could trigger analytics events
      // or update real-time metrics
      print('Recording sale for analytics: ${transaction.id}');
    }
  }
}

// Data models for analytics
class SalesAnalytics {
  final double totalSales;
  final int totalTransactions;
  final double averageOrderValue;
  final double growthRate;

  const SalesAnalytics({
    required this.totalSales,
    required this.totalTransactions,
    required this.averageOrderValue,
    required this.growthRate,
  });
}

class BranchSalesData {
  final String branchId;
  final double sales;

  BranchSalesData(this.branchId, this.sales);
}

class InventoryAnalytics {
  final int totalItems;
  final int lowStockCount;
  final double turnoverRate;
  final double totalValue;

  const InventoryAnalytics({
    required this.totalItems,
    required this.lowStockCount,
    required this.turnoverRate,
    required this.totalValue,
  });
}

class TopProductData {
  final String productId;
  final String productName;
  final int quantitySold;
  final double totalRevenue;

  const TopProductData({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.totalRevenue,
  });
}

class LowStockItem {
  final String productId;
  final String productName;
  final int currentStock;
  final int reorderLevel;
  final String shopId;

  const LowStockItem({
    required this.productId,
    required this.productName,
    required this.currentStock,
    required this.reorderLevel,
    required this.shopId,
  });
}

// Providers
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final service = AnalyticsService();

  // Set development mode if Firebase is not available
  try {
    FirebaseFirestore.instance;
  } catch (e) {
    AnalyticsService.setDevelopmentMode(true);
  }

  return service;
});

final salesAnalyticsProvider =
    FutureProvider.family<SalesAnalytics, AnalyticsPeriod>((ref, period) {
      final service = ref.watch(analyticsServiceProvider);
      final dates = _getPeriodDates(period);
      return service.getSalesAnalytics(
        startDate: dates.start,
        endDate: dates.end,
      );
    });

final branchSalesProvider =
    FutureProvider.family<List<BranchSalesData>, AnalyticsPeriod>((
      ref,
      period,
    ) {
      final service = ref.watch(analyticsServiceProvider);
      final dates = _getPeriodDates(period);
      return service.getSalesByBranch(
        startDate: dates.start,
        endDate: dates.end,
      );
    });

final inventoryAnalyticsProvider = FutureProvider<InventoryAnalytics>((ref) {
  final service = ref.watch(analyticsServiceProvider);
  return service.getInventoryAnalytics();
});

final topProductsProvider =
    FutureProvider.family<List<TopProductData>, AnalyticsPeriod>((ref, period) {
      final service = ref.watch(analyticsServiceProvider);
      final dates = _getPeriodDates(period);
      return service.getTopSellingProducts(
        startDate: dates.start,
        endDate: dates.end,
      );
    });

final lowStockProvider = FutureProvider<List<LowStockItem>>((ref) {
  final service = ref.watch(analyticsServiceProvider);
  return service.getLowStockItems();
});

enum AnalyticsPeriod { today, thisWeek, thisMonth, thisYear }

class PeriodDates {
  final DateTime start;
  final DateTime end;

  PeriodDates(this.start, this.end);
}

PeriodDates _getPeriodDates(AnalyticsPeriod period) {
  final now = DateTime.now();
  switch (period) {
    case AnalyticsPeriod.today:
      return PeriodDates(
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
    case AnalyticsPeriod.thisWeek:
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      return PeriodDates(
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
    case AnalyticsPeriod.thisMonth:
      return PeriodDates(
        DateTime(now.year, now.month, 1),
        DateTime(now.year, now.month + 1, 0, 23, 59, 59),
      );
    case AnalyticsPeriod.thisYear:
      return PeriodDates(
        DateTime(now.year, 1, 1),
        DateTime(now.year, 12, 31, 23, 59, 59),
      );
  }
}
