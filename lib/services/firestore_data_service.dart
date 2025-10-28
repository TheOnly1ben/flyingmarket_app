import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business_models.dart';

/// Firestore Data Service
/// Handles all cloud database operations for real-time sync
class FirestoreDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static FirestoreDataService? _instance;
  FirestoreDataService._internal();
  factory FirestoreDataService() =>
      _instance ??= FirestoreDataService._internal();

  // Collection references
  CollectionReference get usersCollection => _firestore.collection('users');
  CollectionReference get shopsCollection => _firestore.collection('shops');
  CollectionReference get productsCollection =>
      _firestore.collection('products');
  CollectionReference get stocksCollection => _firestore.collection('stocks');
  CollectionReference get salesCollection => _firestore.collection('sales');
  CollectionReference get transactionsCollection =>
      _firestore.collection('transactions');

  /// Initialize Firestore with offline persistence
  Future<void> initialize() async {
    try {
      // Enable offline persistence
      await _firestore.enablePersistence();
      print('✅ Firestore offline persistence enabled');
    } catch (e) {
      print('⚠️ Firestore persistence already enabled or error: $e');
    }
  }

  // ==================== SHOPS ====================

  /// Get all shops as a stream (real-time updates)
  Stream<List<Shop>> getShopsStream() {
    return shopsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Shop.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }).toList();
    });
  }

  /// Add a new shop
  Future<void> addShop(Shop shop) async {
    try {
      await shopsCollection.doc(shop.id).set({
        'name': shop.name,
        'location': shop.location,
        'manager': shop.manager,
        'phone': shop.phone,
        'email': shop.email,
        'createdAt': shop.createdAt.toIso8601String(),
        'isActive': shop.isActive,
      });
      print('✅ Shop added to Firestore: ${shop.name}');
    } catch (e) {
      print('❌ Error adding shop: $e');
      throw e;
    }
  }

  /// Update an existing shop
  Future<void> updateShop(Shop shop) async {
    try {
      await shopsCollection.doc(shop.id).update({
        'name': shop.name,
        'location': shop.location,
        'manager': shop.manager,
        'phone': shop.phone,
        'email': shop.email,
        'isActive': shop.isActive,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      print('✅ Shop updated in Firestore: ${shop.name}');
    } catch (e) {
      print('❌ Error updating shop: $e');
      throw e;
    }
  }

  /// Delete a shop
  Future<void> deleteShop(String shopId) async {
    try {
      await shopsCollection.doc(shopId).delete();
      print('✅ Shop deleted from Firestore: $shopId');
    } catch (e) {
      print('❌ Error deleting shop: $e');
      throw e;
    }
  }

  // ==================== PRODUCTS ====================

  /// Get all products as a stream
  Stream<List<Product>> getProductsStream() {
    return productsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }).toList();
    });
  }

  /// Add a new product
  Future<void> addProduct(Product product) async {
    try {
      await productsCollection.doc(product.id).set({
        'name': product.name,
        'description': product.description,
        'category': product.category.toString().split('.').last,
        'basePrice': product.basePrice,
        'costPrice': product.costPrice,
        'barcode': product.barcode,
        'sku': product.sku,
        'brand': product.brand,
        'model': product.model,
        'specifications': product.specifications,
        'warranty': product.warranty,
        'minStockLevel': product.minStockLevel,
        'reorderLevel': product.reorderLevel,
        'isActive': product.isActive,
        'createdAt': product.createdAt.toIso8601String(),
      });
      print('✅ Product added to Firestore: ${product.name}');
    } catch (e) {
      print('❌ Error adding product: $e');
      throw e;
    }
  }

  /// Update an existing product
  Future<void> updateProduct(Product product) async {
    try {
      await productsCollection.doc(product.id).update({
        'name': product.name,
        'description': product.description,
        'category': product.category.toString().split('.').last,
        'basePrice': product.basePrice,
        'costPrice': product.costPrice,
        'barcode': product.barcode,
        'brand': product.brand,
        'model': product.model,
        'specifications': product.specifications,
        'warranty': product.warranty,
        'minStockLevel': product.minStockLevel,
        'reorderLevel': product.reorderLevel,
        'isActive': product.isActive,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      print('✅ Product updated in Firestore: ${product.name}');
    } catch (e) {
      print('❌ Error updating product: $e');
      throw e;
    }
  }

  // ==================== STOCK ====================

  /// Get stocks by shop as a stream
  Stream<List<Stock>> getStocksByShopStream(String shopId) {
    return stocksCollection.where('shopId', isEqualTo: shopId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return Stock.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }).toList();
    });
  }

  /// Get all stocks as a stream
  Stream<List<Stock>> getAllStocksStream() {
    return stocksCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Stock.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }).toList();
    });
  }

  /// Update stock levels
  Future<void> updateStock(
    String productId,
    String shopId,
    int adjustment,
  ) async {
    try {
      final stockDoc = stocksCollection
          .where('productId', isEqualTo: productId)
          .where('shopId', isEqualTo: shopId)
          .limit(1);

      final querySnapshot = await stockDoc.get();

      if (querySnapshot.docs.isNotEmpty) {
        // Update existing stock
        final doc = querySnapshot.docs.first;
        final currentStock = doc.data() as Map<String, dynamic>;
        final newQuantity =
            (currentStock['availableQuantity'] ?? 0) + adjustment;

        await doc.reference.update({
          'availableQuantity': newQuantity,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      } else {
        // Create new stock entry
        await stocksCollection.add({
          'productId': productId,
          'shopId': shopId,
          'availableQuantity': adjustment > 0 ? adjustment : 0,
          'reservedQuantity': 0,
          'lastUpdated': DateTime.now().toIso8601String(),
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      print('✅ Stock updated in Firestore: $productId at $shopId');
    } catch (e) {
      print('❌ Error updating stock: $e');
      throw e;
    }
  }

  // ==================== SALES ====================

  /// Get sales by shop as a stream
  Stream<List<Sale>> getSalesByShopStream(String shopId) {
    return salesCollection
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Sale.fromJson({
              'id': doc.id,
              ...doc.data() as Map<String, dynamic>,
            });
          }).toList();
        });
  }

  /// Get all sales as a stream
  Stream<List<Sale>> getAllSalesStream() {
    return salesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Sale.fromJson({
              'id': doc.id,
              ...doc.data() as Map<String, dynamic>,
            });
          }).toList();
        });
  }

  /// Record a new sale
  Future<bool> recordSale(Sale sale) async {
    try {
      // Use a batch to ensure atomicity
      final batch = _firestore.batch();

      // Add the sale
      final saleRef = salesCollection.doc(sale.id);
      batch.set(saleRef, {
        'productId': sale.productId,
        'shopId': sale.shopId,
        'customerId': sale.customerId,
        'quantitySold': sale.quantitySold,
        'unitPrice': sale.unitPrice,
        'totalAmount': sale.totalAmount,
        'discount': sale.discount,
        'tax': sale.tax,
        'paymentMethod': sale.paymentMethod.toString().split('.').last,
        'soldBy': sale.soldBy,
        'receiptNumber': sale.receiptNumber,
        'notes': sale.notes,
        'createdAt': sale.createdAt.toIso8601String(),
      });

      // Update stock levels
      final stockQuery = await stocksCollection
          .where('productId', isEqualTo: sale.productId)
          .where('shopId', isEqualTo: sale.shopId)
          .limit(1)
          .get();

      if (stockQuery.docs.isNotEmpty) {
        final stockDoc = stockQuery.docs.first;
        final currentStock = stockDoc.data() as Map<String, dynamic>;
        final newQuantity =
            (currentStock['availableQuantity'] ?? 0) - sale.quantitySold;

        batch.update(stockDoc.reference, {
          'availableQuantity': newQuantity >= 0 ? newQuantity : 0,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      }

      // Commit the batch
      await batch.commit();
      print('✅ Sale recorded in Firestore: ${sale.receiptNumber}');
      return true;
    } catch (e) {
      print('❌ Error recording sale: $e');
      return false;
    }
  }

  // ==================== USERS ====================

  /// Get all users as a stream
  Stream<List<User>> getUsersStream() {
    return usersCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return User.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }).toList();
    });
  }

  /// Get users by shop as a stream
  Stream<List<User>> getUsersByShopStream(String shopId) {
    return usersCollection.where('shopId', isEqualTo: shopId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return User.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }).toList();
    });
  }

  // ==================== ANALYTICS ====================

  /// Get sales analytics for a date range
  Future<Map<String, dynamic>> getSalesAnalytics({
    String? shopId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = salesCollection;

      if (shopId != null) {
        query = query.where('shopId', isEqualTo: shopId);
      }

      if (startDate != null && endDate != null) {
        query = query
            .where(
              'createdAt',
              isGreaterThanOrEqualTo: startDate.toIso8601String(),
            )
            .where('createdAt', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get();

      double totalAmount = 0;
      int totalSales = snapshot.docs.length;
      int totalItems = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        totalAmount += (data['totalAmount'] ?? 0.0);
        totalItems += (data['quantitySold'] ?? 0);
      }

      return {
        'totalAmount': totalAmount,
        'totalSales': totalSales,
        'totalItems': totalItems,
        'averageSale': totalSales > 0 ? totalAmount / totalSales : 0,
      };
    } catch (e) {
      print('❌ Error getting sales analytics: $e');
      return {
        'totalAmount': 0.0,
        'totalSales': 0,
        'totalItems': 0,
        'averageSale': 0.0,
      };
    }
  }

  // ==================== DATA MIGRATION ====================

  /// Migrate local data to Firestore (one-time operation)
  Future<void> migrateLocalDataToFirestore({
    List<Shop>? shops,
    List<Product>? products,
    List<User>? users,
    List<Stock>? stocks,
    List<Sale>? sales,
  }) async {
    print('🔄 Starting data migration to Firestore...');

    try {
      // Migrate shops
      if (shops != null) {
        for (final shop in shops) {
          await addShop(shop);
        }
        print('✅ Migrated ${shops.length} shops');
      }

      // Migrate products
      if (products != null) {
        for (final product in products) {
          await addProduct(product);
        }
        print('✅ Migrated ${products.length} products');
      }

      // Migrate stocks
      if (stocks != null) {
        for (final stock in stocks) {
          await stocksCollection.doc().set({
            'productId': stock.productId,
            'shopId': stock.shopId,
            'availableQuantity': stock.availableQuantity,
            'reservedQuantity': stock.reservedQuantity,
            'lastUpdated': stock.lastUpdated.toIso8601String(),
            'createdAt': DateTime.now().toIso8601String(),
          });
        }
        print('✅ Migrated ${stocks.length} stock entries');
      }

      // Migrate sales
      if (sales != null) {
        for (final sale in sales) {
          await salesCollection.doc(sale.id).set({
            'productId': sale.productId,
            'shopId': sale.shopId,
            'customerId': sale.customerId,
            'quantitySold': sale.quantitySold,
            'unitPrice': sale.unitPrice,
            'totalAmount': sale.totalAmount,
            'discount': sale.discount,
            'tax': sale.tax,
            'paymentMethod': sale.paymentMethod.toString().split('.').last,
            'soldBy': sale.soldBy,
            'receiptNumber': sale.receiptNumber,
            'notes': sale.notes,
            'createdAt': sale.createdAt.toIso8601String(),
          });
        }
        print('✅ Migrated ${sales.length} sales');
      }

      print('✅ Data migration completed successfully');
    } catch (e) {
      print('❌ Data migration failed: $e');
      throw e;
    }
  }

  // ==================== OFFLINE SUPPORT ====================

  /// Check Firestore connectivity
  Future<bool> isConnected() async {
    try {
      await _firestore.enableNetwork();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Enable offline mode
  Future<void> enableOfflineMode() async {
    try {
      await _firestore.disableNetwork();
      print('✅ Offline mode enabled');
    } catch (e) {
      print('❌ Error enabling offline mode: $e');
    }
  }

  /// Enable online mode
  Future<void> enableOnlineMode() async {
    try {
      await _firestore.enableNetwork();
      print('✅ Online mode enabled');
    } catch (e) {
      print('❌ Error enabling online mode: $e');
    }
  }
}

// Provider for Firestore data service
final firestoreDataServiceProvider = Provider<FirestoreDataService>((ref) {
  return FirestoreDataService();
});
