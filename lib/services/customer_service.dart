import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/business_models.dart';

class CustomerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  static const String _collection = 'customers';
  static const String _purchaseHistoryCollection = 'purchase_history';

  // Development mode flag - set to true when Firebase is not available
  static bool _developmentMode = false;
  static final List<Customer> _mockCustomers = [];
  static final List<PurchaseHistory> _mockPurchaseHistory = [];

  static void setDevelopmentMode(bool enabled) {
    _developmentMode = enabled;
    if (enabled) {
      _initializeMockData();
    }
  }

  static void _initializeMockData() {
    if (_mockCustomers.isEmpty) {
      _mockCustomers.addAll([
        Customer(
          id: 'cust1',
          name: 'John Mwangi',
          phone: '+255123456789',
          email: 'john.mwangi@email.com',
          loyaltyPoints: 250,
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
          lastPurchaseAt: DateTime.now().subtract(const Duration(days: 5)),
          address: 'Dar es Salaam, Tanzania',
        ),
        Customer(
          id: 'cust2',
          name: 'Grace Kilimo',
          phone: '+255987654321',
          email: 'grace.kilimo@email.com',
          loyaltyPoints: 580,
          createdAt: DateTime.now().subtract(const Duration(days: 60)),
          lastPurchaseAt: DateTime.now().subtract(const Duration(days: 12)),
          address: 'Mwanza, Tanzania',
        ),
        Customer(
          id: 'cust3',
          name: 'Peter Masawe',
          phone: '+255456789123',
          email: 'peter.masawe@email.com',
          loyaltyPoints: 1250,
          createdAt: DateTime.now().subtract(const Duration(days: 90)),
          lastPurchaseAt: DateTime.now().subtract(const Duration(days: 3)),
          address: 'Arusha, Tanzania',
        ),
      ]);

      _mockPurchaseHistory.addAll([
        PurchaseHistory(
          id: 'ph1',
          customerId: 'cust1',
          saleId: 'sale1',
          productId: 'product1',
          shopId: 'tarangire',
          quantity: 1,
          totalAmount: 120000,
          loyaltyPointsEarned: 25,
          purchaseDate: DateTime.now().subtract(const Duration(days: 5)),
        ),
        PurchaseHistory(
          id: 'ph2',
          customerId: 'cust2',
          saleId: 'sale2',
          productId: 'product2',
          shopId: 'serengeti',
          quantity: 2,
          totalAmount: 45000,
          loyaltyPointsEarned: 15,
          purchaseDate: DateTime.now().subtract(const Duration(days: 12)),
        ),
      ]);
    }
  }

  // Create a new customer
  Future<Customer> createCustomer(Customer customer) async {
    if (_developmentMode) {
      final newCustomer = customer.copyWith(
        id: customer.id.isEmpty ? _uuid.v4() : customer.id,
        createdAt: DateTime.now(),
      );
      _mockCustomers.add(newCustomer);
      return newCustomer;
    }

    try {
      final id = customer.id.isEmpty ? _uuid.v4() : customer.id;
      final customerData = customer.copyWith(id: id, createdAt: DateTime.now());

      await _firestore
          .collection(_collection)
          .doc(id)
          .set(customerData.toJson());
      return customerData;
    } catch (e) {
      throw Exception('Failed to create customer: $e');
    }
  }

  // Get customer by ID
  Future<Customer?> getCustomer(String customerId) async {
    if (_developmentMode) {
      try {
        return _mockCustomers.firstWhere((c) => c.id == customerId);
      } catch (e) {
        return null;
      }
    }

    try {
      final doc = await _firestore
          .collection(_collection)
          .doc(customerId)
          .get();
      if (doc.exists && doc.data() != null) {
        return Customer.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get customer: $e');
    }
  }

  // Search customers by phone or name
  Future<List<Customer>> searchCustomers(String query) async {
    if (_developmentMode) {
      final lowerQuery = query.toLowerCase();
      return _mockCustomers.where((customer) {
        return customer.name.toLowerCase().contains(lowerQuery) ||
            customer.phone.contains(query) ||
            customer.email.toLowerCase().contains(lowerQuery);
      }).toList();
    }

    try {
      // Search by name
      final nameQuery = await _firestore
          .collection(_collection)
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      // Search by phone
      final phoneQuery = await _firestore
          .collection(_collection)
          .where('phone', isEqualTo: query)
          .get();

      final results = <Customer>[];
      for (final doc in nameQuery.docs) {
        results.add(Customer.fromJson(doc.data()));
      }
      for (final doc in phoneQuery.docs) {
        if (!results.any((c) => c.id == doc.id)) {
          results.add(Customer.fromJson(doc.data()));
        }
      }

      return results;
    } catch (e) {
      throw Exception('Failed to search customers: $e');
    }
  }

  // Get all customers (admin only)
  Stream<List<Customer>> getAllCustomers() {
    if (_developmentMode) {
      return Stream.value(_mockCustomers);
    }

    return _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Customer.fromJson(doc.data()))
              .toList();
        });
  }

  // Update customer
  Future<Customer> updateCustomer(Customer customer) async {
    if (_developmentMode) {
      final index = _mockCustomers.indexWhere((c) => c.id == customer.id);
      if (index != -1) {
        _mockCustomers[index] = customer;
        return customer;
      }
      throw Exception('Customer not found');
    }

    try {
      await _firestore
          .collection(_collection)
          .doc(customer.id)
          .update(customer.toJson());
      return customer;
    } catch (e) {
      throw Exception('Failed to update customer: $e');
    }
  }

  // Update loyalty points
  Future<Customer> updateLoyaltyPoints(String customerId, int points) async {
    final customer = await getCustomer(customerId);
    if (customer == null) {
      throw Exception('Customer not found');
    }

    final updatedCustomer = customer.addLoyaltyPoints(points);
    return await updateCustomer(updatedCustomer);
  }

  // Record purchase history
  Future<void> recordPurchase(PurchaseHistory purchase) async {
    if (_developmentMode) {
      _mockPurchaseHistory.add(purchase);
      return;
    }

    try {
      await _firestore
          .collection(_purchaseHistoryCollection)
          .doc(purchase.id)
          .set(purchase.toJson());
    } catch (e) {
      throw Exception('Failed to record purchase: $e');
    }
  }

  // Get customer purchase history
  Stream<List<PurchaseHistory>> getCustomerPurchaseHistory(String customerId) {
    if (_developmentMode) {
      final history = _mockPurchaseHistory
          .where((p) => p.customerId == customerId)
          .toList();
      history.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      return Stream.value(history);
    }

    return _firestore
        .collection(_purchaseHistoryCollection)
        .where('customerId', isEqualTo: customerId)
        .orderBy('purchaseDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PurchaseHistory.fromJson(doc.data()))
              .toList();
        });
  }

  // Get top customers by loyalty points
  Future<List<Customer>> getTopCustomers({int limit = 10}) async {
    if (_developmentMode) {
      final customers = List<Customer>.from(_mockCustomers);
      customers.sort((a, b) => b.loyaltyPoints.compareTo(a.loyaltyPoints));
      return customers.take(limit).toList();
    }

    try {
      final query = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .orderBy('loyaltyPoints', descending: true)
          .limit(limit)
          .get();

      return query.docs.map((doc) => Customer.fromJson(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to get top customers: $e');
    }
  }

  // Calculate loyalty points for a purchase
  static int calculateLoyaltyPoints(double totalAmount) {
    // 1 point per 5000 TZS spent (adjust as needed)
    return (totalAmount / 5000).floor();
  }

  // Delete customer (soft delete)
  Future<void> deleteCustomer(String customerId) async {
    if (_developmentMode) {
      _mockCustomers.removeWhere((c) => c.id == customerId);
      return;
    }

    try {
      await _firestore.collection(_collection).doc(customerId).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Failed to delete customer: $e');
    }
  }

  // Add loyalty points to a customer
  Future<void> addLoyaltyPoints(String customerId, int points) async {
    if (_developmentMode) {
      final customerIndex = _mockCustomers.indexWhere(
        (c) => c.id == customerId,
      );
      if (customerIndex != -1) {
        final customer = _mockCustomers[customerIndex];
        _mockCustomers[customerIndex] = customer.copyWith(
          loyaltyPoints: customer.loyaltyPoints + points,
        );
      }
      return;
    }

    try {
      final customerDoc = await _firestore
          .collection(_collection)
          .doc(customerId)
          .get();
      if (customerDoc.exists) {
        final currentPoints = customerDoc.data()?['loyaltyPoints'] ?? 0;
        await _firestore.collection(_collection).doc(customerId).update({
          'loyaltyPoints': currentPoints + points,
        });
      }
    } catch (e) {
      throw Exception('Failed to add loyalty points: $e');
    }
  }
}

// Provider for customer service
final customerServiceProvider = Provider<CustomerService>((ref) {
  final service = CustomerService();

  // Set development mode if Firebase is not available
  try {
    FirebaseFirestore.instance;
  } catch (e) {
    CustomerService.setDevelopmentMode(true);
  }

  return service;
});

// Providers for customer data
final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  final service = ref.watch(customerServiceProvider);
  return service.getAllCustomers();
});

final customerProvider = FutureProvider.family<Customer?, String>((
  ref,
  customerId,
) {
  final service = ref.watch(customerServiceProvider);
  return service.getCustomer(customerId);
});

final customerPurchaseHistoryProvider =
    StreamProvider.family<List<PurchaseHistory>, String>((ref, customerId) {
      final service = ref.watch(customerServiceProvider);
      return service.getCustomerPurchaseHistory(customerId);
    });

final topCustomersProvider = FutureProvider<List<Customer>>((ref) {
  final service = ref.watch(customerServiceProvider);
  return service.getTopCustomers();
});
