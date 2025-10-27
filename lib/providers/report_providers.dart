import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business_models.dart';
import '../services/data_service.dart';
import 'app_providers.dart';

/// Enhanced reporting and analytics provider for FlyingMarket
/// Computes weekly/monthly summaries, top products, and performance metrics

class ReportData {
  final double totalSales;
  final int totalItems;
  final int lowStockCount;
  final List<ProductSalesReport> topProducts;
  final List<ShopPerformance> shopPerformance;
  final List<Stock> lowStockItems;
  final DateTime startDate;
  final DateTime endDate;

  const ReportData({
    required this.totalSales,
    required this.totalItems,
    required this.lowStockCount,
    required this.topProducts,
    required this.shopPerformance,
    required this.lowStockItems,
    required this.startDate,
    required this.endDate,
  });
}

class ProductSalesReport {
  final Product product;
  final int totalQuantitySold;
  final double totalRevenue;
  final int numberOfShops;

  const ProductSalesReport({
    required this.product,
    required this.totalQuantitySold,
    required this.totalRevenue,
    required this.numberOfShops,
  });
}

class ShopPerformance {
  final Shop shop;
  final double totalSales;
  final int totalItems;
  final int lowStockCount;
  final List<ProductSalesReport> topProducts;

  const ShopPerformance({
    required this.shop,
    required this.totalSales,
    required this.totalItems,
    required this.lowStockCount,
    required this.topProducts,
  });
}

class TransactionLog {
  final String id;
  final String productId;
  final String shopId;
  final String userId;
  final TransactionType type;
  final int quantity;
  final double value;
  final DateTime timestamp;
  final String notes;

  const TransactionLog({
    required this.id,
    required this.productId,
    required this.shopId,
    required this.userId,
    required this.type,
    required this.quantity,
    required this.value,
    required this.timestamp,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'shopId': shopId,
      'userId': userId,
      'type': type.toString(),
      'quantity': quantity,
      'value': value,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  factory TransactionLog.fromJson(Map<String, dynamic> json) {
    return TransactionLog(
      id: json['id'],
      productId: json['productId'],
      shopId: json['shopId'],
      userId: json['userId'],
      type: TransactionType.values.firstWhere(
        (e) => e.toString() == json['type'],
      ),
      quantity: json['quantity'],
      value: json['value'].toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      notes: json['notes'],
    );
  }
}

enum TransactionType { sale, stockAdded, stockRemoved, stockAdjustment }

// Report Provider
final reportProvider =
    StateNotifierProvider<ReportNotifier, AsyncValue<ReportData>>((ref) {
      return ReportNotifier(ref.read(dataServiceProvider));
    });

class ReportNotifier extends StateNotifier<AsyncValue<ReportData>> {
  final DataService _dataService;

  ReportNotifier(this._dataService) : super(const AsyncValue.loading()) {
    generateReport();
  }

  Future<void> generateReport({
    DateTime? startDate,
    DateTime? endDate,
    String? shopId,
  }) async {
    state = const AsyncValue.loading();

    try {
      final now = DateTime.now();
      final start =
          startDate ?? DateTime(now.year, now.month, 1); // Month start
      final end = endDate ?? now;

      // Get filtered sales data
      final sales = _dataService
          .getSalesByDateRange(start, end)
          .where((sale) => shopId == null || sale.shopId == shopId)
          .toList();

      // Calculate total sales and items
      final totalSales = sales.fold(0.0, (sum, sale) => sum + sale.totalPrice);
      final totalItems = sales.fold(0, (sum, sale) => sum + sale.quantitySold);

      // Get low stock items
      final lowStockItems = _dataService
          .getLowStockItems()
          .where((stock) => shopId == null || stock.shopId == shopId)
          .toList();

      // Calculate top products
      final productSalesMap = <String, ProductSalesData>{};
      for (final sale in sales) {
        final key = sale.productId;
        if (productSalesMap.containsKey(key)) {
          productSalesMap[key]!.addSale(sale.quantitySold, sale.totalPrice);
        } else {
          final product = _dataService.getProductById(sale.productId);
          if (product != null) {
            productSalesMap[key] = ProductSalesData(product);
            productSalesMap[key]!.addSale(sale.quantitySold, sale.totalPrice);
          }
        }
      }

      final topProducts =
          productSalesMap.values
              .map(
                (data) => ProductSalesReport(
                  product: data.product,
                  totalQuantitySold: data.totalQuantity,
                  totalRevenue: data.totalRevenue,
                  numberOfShops: data.shops.length,
                ),
              )
              .toList()
            ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

      // Calculate shop performance
      final shopPerformanceList = <ShopPerformance>[];
      for (final shop in _dataService.shops) {
        if (shopId != null && shop.id != shopId) continue;

        final shopSales = sales
            .where((sale) => sale.shopId == shop.id)
            .toList();
        final shopTotalSales = shopSales.fold(
          0.0,
          (sum, sale) => sum + sale.totalPrice,
        );
        final shopTotalItems = shopSales.fold(
          0,
          (sum, sale) => sum + sale.quantitySold,
        );
        final shopLowStockCount = lowStockItems
            .where((stock) => stock.shopId == shop.id)
            .length;

        // Top products for this shop
        final shopProductSalesMap = <String, ProductSalesData>{};
        for (final sale in shopSales) {
          final key = sale.productId;
          if (shopProductSalesMap.containsKey(key)) {
            shopProductSalesMap[key]!.addSale(
              sale.quantitySold,
              sale.totalPrice,
            );
          } else {
            final product = _dataService.getProductById(sale.productId);
            if (product != null) {
              shopProductSalesMap[key] = ProductSalesData(product);
              shopProductSalesMap[key]!.addSale(
                sale.quantitySold,
                sale.totalPrice,
              );
            }
          }
        }

        final shopTopProducts =
            shopProductSalesMap.values
                .map(
                  (data) => ProductSalesReport(
                    product: data.product,
                    totalQuantitySold: data.totalQuantity,
                    totalRevenue: data.totalRevenue,
                    numberOfShops: 1,
                  ),
                )
                .toList()
              ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

        shopPerformanceList.add(
          ShopPerformance(
            shop: shop,
            totalSales: shopTotalSales,
            totalItems: shopTotalItems,
            lowStockCount: shopLowStockCount,
            topProducts: shopTopProducts.take(5).toList(),
          ),
        );
      }

      final reportData = ReportData(
        totalSales: totalSales,
        totalItems: totalItems,
        lowStockCount: lowStockItems.length,
        topProducts: topProducts.take(10).toList(),
        shopPerformance: shopPerformanceList,
        lowStockItems: lowStockItems,
        startDate: start,
        endDate: end,
      );

      state = AsyncValue.data(reportData);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void refreshReport() {
    generateReport();
  }
}

// Helper class for calculating product sales
class ProductSalesData {
  final Product product;
  int totalQuantity = 0;
  double totalRevenue = 0.0;
  final Set<String> shops = {};

  ProductSalesData(this.product);

  void addSale(int quantity, double revenue) {
    totalQuantity += quantity;
    totalRevenue += revenue;
  }
}

// Transaction History Provider
final transactionProvider =
    StateNotifierProvider<TransactionNotifier, List<TransactionLog>>((ref) {
      return TransactionNotifier();
    });

class TransactionNotifier extends StateNotifier<List<TransactionLog>> {
  TransactionNotifier() : super([]);

  void addTransaction(TransactionLog transaction) {
    state = [...state, transaction];
  }

  void addSaleTransaction(Sale sale, Product product, Shop shop, User user) {
    final transaction = TransactionLog(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      productId: sale.productId,
      shopId: sale.shopId,
      userId: sale.userId,
      type: TransactionType.sale,
      quantity: sale.quantitySold,
      value: sale.totalPrice,
      timestamp: sale.saleDate,
      notes: 'Sale: ${product.name} - ${sale.quantitySold}x at ${shop.name}',
    );
    addTransaction(transaction);
  }

  void addStockTransaction({
    required String productId,
    required String shopId,
    required String userId,
    required TransactionType type,
    required int quantity,
    required String notes,
  }) {
    final transaction = TransactionLog(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      productId: productId,
      shopId: shopId,
      userId: userId,
      type: type,
      quantity: quantity,
      value: 0.0,
      timestamp: DateTime.now(),
      notes: notes,
    );
    addTransaction(transaction);
  }

  List<TransactionLog> getTransactionsByShop(String shopId) {
    return state.where((transaction) => transaction.shopId == shopId).toList();
  }

  List<TransactionLog> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) {
    return state
        .where(
          (transaction) =>
              transaction.timestamp.isAfter(start) &&
              transaction.timestamp.isBefore(end),
        )
        .toList();
  }
}

// Analytics Provider for real-time dashboard data
final analyticsProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(ref.read(dataServiceProvider));
});

class AnalyticsService {
  final DataService _dataService;

  AnalyticsService(this._dataService);

  int getTotalProducts() {
    return _dataService.products.length;
  }

  double getTotalSalesAllTime() {
    return _dataService.getTotalSalesAmount();
  }

  double getTodaysSalesAmount({String? shopId}) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _dataService.getTotalSalesAmount(
      shopId: shopId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  int getTodaysItemsSold({String? shopId}) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _dataService.getTotalItemsSold(
      shopId: shopId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  List<ProductSalesReport> getTopSellingProducts({int limit = 3}) {
    final sales = _dataService.sales;
    final productSalesMap = <String, ProductSalesData>{};

    for (final sale in sales) {
      final key = sale.productId;
      if (productSalesMap.containsKey(key)) {
        productSalesMap[key]!.addSale(sale.quantitySold, sale.totalPrice);
      } else {
        final product = _dataService.getProductById(sale.productId);
        if (product != null) {
          productSalesMap[key] = ProductSalesData(product);
          productSalesMap[key]!.addSale(sale.quantitySold, sale.totalPrice);
        }
      }
    }

    return productSalesMap.values
        .map(
          (data) => ProductSalesReport(
            product: data.product,
            totalQuantitySold: data.totalQuantity,
            totalRevenue: data.totalRevenue,
            numberOfShops: 1,
          ),
        )
        .toList()
      ..sort((a, b) => b.totalQuantitySold.compareTo(a.totalQuantitySold))
      ..take(limit);
  }

  Map<String, double> getSalesByShop() {
    final salesByShop = <String, double>{};

    for (final shop in _dataService.shops) {
      final shopSales = _dataService.getTotalSalesAmount(shopId: shop.id);
      salesByShop[shop.name] = shopSales;
    }

    return salesByShop;
  }

  Map<String, double> getSalesByCategory() {
    final salesByCategory = <String, double>{};

    for (final sale in _dataService.sales) {
      final product = _dataService.getProductById(sale.productId);
      if (product != null) {
        final category = product.category.toString().split('.').last;
        salesByCategory[category] =
            (salesByCategory[category] ?? 0) + sale.totalPrice;
      }
    }

    return salesByCategory;
  }

  int getStockCountForShop(String shopId) {
    final stocks = _dataService.getStockByShop(shopId);
    return stocks.fold(0, (sum, stock) => sum + stock.quantity);
  }
}
