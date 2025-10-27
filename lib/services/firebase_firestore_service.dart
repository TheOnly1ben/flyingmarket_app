import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business_models.dart';

class FirebaseFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  CollectionReference get usersCollection => _firestore.collection('users');
  CollectionReference get shopsCollection => _firestore.collection('shops');
  CollectionReference get productsCollection =>
      _firestore.collection('products');
  CollectionReference get salesCollection => _firestore.collection('sales');
  CollectionReference get transactionsCollection =>
      _firestore.collection('transactions');
  CollectionReference get reportsCollection => _firestore.collection('reports');

  // ===== SHOPS =====

  // Get all shops stream
  Stream<List<Shop>> getShopsStream() {
    return shopsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Shop(
          id: data['id'],
          name: data['name'],
          location: data['location'],
          address:
              data['address'] ??
              data['location'], // Use location as fallback for address
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          managerId: data['managerId'],
        );
      }).toList();
    });
  }

  // Add or update shop
  Future<void> saveShop(Shop shop) async {
    await shopsCollection.doc(shop.id).set({
      'id': shop.id,
      'name': shop.name,
      'location': shop.location,
      'address': shop.address,
      'createdAt': Timestamp.fromDate(shop.createdAt),
      'phoneNumber': shop.phoneNumber,
      'managerId': shop.managerId,
      'isActive': shop.isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ===== PRODUCTS =====

  // Get all products stream
  Stream<List<Product>> getProductsStream() {
    return productsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Product(
          id: data['id'],
          name: data['name'],
          category: ProductCategory.values.firstWhere(
            (e) => e.toString() == data['category'],
            orElse: () => ProductCategory.phone,
          ),
          price: (data['price'] as num).toDouble(),
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          description: data['description'],
          brand: data['brand'],
          model: data['model'],
          imageUrl: data['imageUrl'],
          reorderLevel: data['reorderLevel'] ?? 10,
        );
      }).toList();
    });
  }

  // Add or update product
  Future<void> saveProduct(Product product) async {
    await productsCollection.doc(product.id).set({
      'id': product.id,
      'name': product.name,
      'category': product.category.toString(),
      'price': product.price,
      'createdAt': Timestamp.fromDate(product.createdAt),
      'description': product.description,
      'brand': product.brand,
      'model': product.model,
      'imageUrl': product.imageUrl,
      'reorderLevel': product.reorderLevel,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Update product stock for specific shop
  Future<void> updateProductStock(
    String productId,
    String shopId,
    int newQuantity,
  ) async {
    await productsCollection.doc(productId).update({
      'shopQuantities.$shopId': newQuantity,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ===== SALES =====

  // Get sales stream
  Stream<List<Sale>> getSalesStream({String? shopId}) {
    Query query = salesCollection.orderBy('saleDate', descending: true);

    if (shopId != null) {
      query = query.where('shopId', isEqualTo: shopId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Sale(
          id: data['id'],
          productId: data['productId'],
          shopId: data['shopId'],
          userId: data['userId'],
          quantitySold: data['quantitySold'],
          unitPrice: (data['unitPrice'] as num).toDouble(),
          totalPrice: (data['totalPrice'] as num).toDouble(),
          saleDate: (data['saleDate'] as Timestamp).toDate(),
          customerName: data['customerName'],
          customerPhone: data['customerPhone'],
          paymentMethod: data['paymentMethod'] != null
              ? PaymentMethod.values.firstWhere(
                  (e) => e.name == data['paymentMethod'],
                )
              : null,
          notes: data['notes'],
        );
      }).toList();
    });
  }

  // Add sale
  Future<void> addSale(Sale sale) async {
    final batch = _firestore.batch();

    // Add sale record
    batch.set(salesCollection.doc(sale.id), {
      'id': sale.id,
      'productId': sale.productId,
      'shopId': sale.shopId,
      'userId': sale.userId,
      'quantitySold': sale.quantitySold,
      'unitPrice': sale.unitPrice,
      'totalPrice': sale.totalPrice,
      'saleDate': Timestamp.fromDate(sale.saleDate),
      'customerName': sale.customerName,
      'customerPhone': sale.customerPhone,
      'paymentMethod': sale.paymentMethod?.name,
      'notes': sale.notes,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Add transaction record
    batch.set(transactionsCollection.doc(), {
      'type': 'sale',
      'shopId': sale.shopId,
      'productId': sale.productId,
      'quantity': sale.quantitySold,
      'amount': sale.totalPrice,
      'date': Timestamp.fromDate(sale.saleDate),
      'notes': 'Sale to customer: ${sale.customerName ?? "Walk-in"}',
      'userId': sale.userId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // ===== TRANSACTIONS =====

  // Get transactions stream
  Stream<List<Map<String, dynamic>>> getTransactionsStream({String? shopId}) {
    Query query = transactionsCollection.orderBy('date', descending: true);

    if (shopId != null) {
      query = query.where('shopId', isEqualTo: shopId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'type': data['type'],
          'shopId': data['shopId'],
          'productId': data['productId'],
          'quantity': data['quantity'],
          'amount': (data['amount'] as num?)?.toDouble(),
          'date': (data['date'] as Timestamp).toDate(),
          'notes': data['notes'],
          'userId': data['userId'],
        };
      }).toList();
    });
  }

  // Add transaction
  Future<void> addTransaction({
    required String type,
    required String shopId,
    required String productId,
    required int quantity,
    double? amount,
    required String notes,
    String? userId,
  }) async {
    await transactionsCollection.add({
      'type': type,
      'shopId': shopId,
      'productId': productId,
      'quantity': quantity,
      'amount': amount,
      'date': FieldValue.serverTimestamp(),
      'notes': notes,
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ===== REPORTS =====

  // Save report metadata
  Future<void> saveReportMetadata({
    required String reportId,
    required String title,
    required DateTime generatedDate,
    required Map<String, dynamic> parameters,
    String? filePath,
  }) async {
    await reportsCollection.doc(reportId).set({
      'id': reportId,
      'title': title,
      'generatedDate': Timestamp.fromDate(generatedDate),
      'parameters': parameters,
      'filePath': filePath,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get reports stream
  Stream<List<Map<String, dynamic>>> getReportsStream() {
    return reportsCollection
        .orderBy('generatedDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'title': data['title'],
              'generatedDate': (data['generatedDate'] as Timestamp).toDate(),
              'parameters': data['parameters'],
              'filePath': data['filePath'],
            };
          }).toList();
        });
  }

  // ===== BATCH OPERATIONS =====

  // Initialize default data (migration from local)
  Future<void> initializeDefaultData() async {
    // Initialize shops
    final now = DateTime.now();
    final shops = [
      Shop(
        id: 'tarangire',
        name: 'Tarangire Shop',
        location: 'Tarangire National Park',
        address: 'Tarangire National Park Area',
        createdAt: now,
        managerId: 'tarangire',
      ),
      Shop(
        id: 'serengeti',
        name: 'Serengeti Shop',
        location: 'Serengeti National Park',
        address: 'Serengeti Area',
        createdAt: now,
        managerId: 'serengeti',
      ),
      Shop(
        id: 'ngorongoro',
        name: 'Ngorongoro Shop',
        location: 'Ngorongoro Conservation Area',
        address: 'Ngorongoro Conservation Area',
        createdAt: now,
        managerId: 'ngorongoro',
      ),
      Shop(
        id: 'manyara',
        name: 'Lake Manyara Shop',
        location: 'Lake Manyara National Park',
        address: 'Lake Manyara National Park',
        createdAt: now,
        managerId: 'manyara',
      ),
      Shop(
        id: 'kilimanjaro',
        name: 'Kilimanjaro Shop',
        location: 'Mount Kilimanjaro',
        address: 'Kilimanjaro Region',
        createdAt: now,
        managerId: 'kilimanjaro',
      ),
      Shop(
        id: 'congo',
        name: 'Congo Shop',
        location: 'Congo Basin',
        address: 'Congo Street',
        createdAt: now,
        managerId: 'congo',
      ),
    ];

    final batch = _firestore.batch();
    for (final shop in shops) {
      batch.set(shopsCollection.doc(shop.id), {
        'id': shop.id,
        'name': shop.name,
        'location': shop.location,
        'address': shop.address,
        'createdAt': Timestamp.fromDate(shop.createdAt),
        'phoneNumber': shop.phoneNumber,
        'managerId': shop.managerId,
        'isActive': shop.isActive,
      });
    }

    await batch.commit();
    print('Initialized ${shops.length} shops in Firestore');
  }

  // Bulk upload products
  Future<void> uploadProducts(List<Product> products) async {
    final batch = _firestore.batch();

    for (final product in products) {
      batch.set(productsCollection.doc(product.id), {
        'id': product.id,
        'name': product.name,
        'category': product.category.toString(),
        'price': product.price,
        'createdAt': Timestamp.fromDate(product.createdAt),
        'description': product.description,
        'brand': product.brand,
        'model': product.model,
        'imageUrl': product.imageUrl,
        'reorderLevel': product.reorderLevel,
      });
    }

    await batch.commit();
    print('Uploaded ${products.length} products to Firestore');
  }

  // Bulk upload sales
  Future<void> uploadSales(List<Sale> sales) async {
    final batch = _firestore.batch();

    for (final sale in sales) {
      batch.set(salesCollection.doc(sale.id), {
        'id': sale.id,
        'productId': sale.productId,
        'shopId': sale.shopId,
        'userId': sale.userId,
        'quantitySold': sale.quantitySold,
        'unitPrice': sale.unitPrice,
        'totalPrice': sale.totalPrice,
        'saleDate': Timestamp.fromDate(sale.saleDate),
        'customerName': sale.customerName,
        'customerPhone': sale.customerPhone,
        'paymentMethod': sale.paymentMethod?.name,
        'notes': sale.notes,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    print('Uploaded ${sales.length} sales to Firestore');
  }
}

// Providers
final firebaseFirestoreServiceProvider = Provider<FirebaseFirestoreService>((
  ref,
) {
  return FirebaseFirestoreService();
});

// Stream providers for real-time data
final cloudShopsProvider = StreamProvider<List<Shop>>((ref) {
  final firestoreService = ref.watch(firebaseFirestoreServiceProvider);
  return firestoreService.getShopsStream();
});

final cloudProductsProvider = StreamProvider<List<Product>>((ref) {
  final firestoreService = ref.watch(firebaseFirestoreServiceProvider);
  return firestoreService.getProductsStream();
});

final cloudSalesProvider = StreamProvider.family<List<Sale>, String?>((
  ref,
  shopId,
) {
  final firestoreService = ref.watch(firebaseFirestoreServiceProvider);
  return firestoreService.getSalesStream(shopId: shopId);
});

final cloudTransactionsProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String?>((ref, shopId) {
      final firestoreService = ref.watch(firebaseFirestoreServiceProvider);
      return firestoreService.getTransactionsStream(shopId: shopId);
    });

final cloudReportsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final firestoreService = ref.watch(firebaseFirestoreServiceProvider);
  return firestoreService.getReportsStream();
});
