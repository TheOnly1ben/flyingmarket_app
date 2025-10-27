// Business models for FlyingMarket - a phone retail management system
/// This allows us to implement business logic immediately
library;

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? shopId; // For workers, this is their assigned shop
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isActive;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.shopId,
    required this.createdAt,
    this.lastLoginAt,
    this.isActive = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: _parseUserRole(json['role'] as String),
      shopId: json['shopId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  static UserRole _parseUserRole(String roleString) {
    switch (roleString.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'worker':
        return UserRole.worker;
      default:
        return UserRole.worker; // Default fallback
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'shopId': shopId,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isActive': isActive,
    };
  }

  bool get isAdmin => role == UserRole.admin;
  bool get isWorker => role == UserRole.worker;

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? shopId,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      shopId: shopId ?? this.shopId,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

enum UserRole { admin, worker }

class Shop {
  final String id;
  final String name;
  final String location;
  final String address;
  final DateTime createdAt;
  final String? phoneNumber;
  final String? managerId;
  final bool isActive;

  const Shop({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.createdAt,
    this.phoneNumber,
    this.managerId,
    this.isActive = true,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      address: json['address'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      phoneNumber: json['phoneNumber'] as String?,
      managerId: json['managerId'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'phoneNumber': phoneNumber,
      'managerId': managerId,
      'isActive': isActive,
    };
  }
}

class Product {
  final String id;
  final String name;
  final ProductCategory category;
  final double price;
  final DateTime createdAt;
  final String? description;
  final String? brand;
  final String? model;
  final String? imageUrl;
  final int reorderLevel;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.createdAt,
    this.description,
    this.brand,
    this.model,
    this.imageUrl,
    this.reorderLevel = 10,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: ProductCategory.values.byName(json['category'] as String),
      price: (json['price'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      description: json['description'] as String?,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      imageUrl: json['imageUrl'] as String?,
      reorderLevel: json['reorderLevel'] as int? ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'price': price,
      'createdAt': createdAt.toIso8601String(),
      'description': description,
      'brand': brand,
      'model': model,
      'imageUrl': imageUrl,
      'reorderLevel': reorderLevel,
    };
  }
}

enum ProductCategory {
  phone,
  accessory,
  charger,
  watch,
  headphones,
  phoneCase,
  screenProtector,
  cable,
  powerBank,
  other,
}

extension ProductCategoryX on ProductCategory {
  String get displayName {
    switch (this) {
      case ProductCategory.phone:
        return 'Phone';
      case ProductCategory.accessory:
        return 'Accessory';
      case ProductCategory.charger:
        return 'Charger';
      case ProductCategory.watch:
        return 'Watch';
      case ProductCategory.headphones:
        return 'Headphones';
      case ProductCategory.phoneCase:
        return 'Phone Case';
      case ProductCategory.screenProtector:
        return 'Screen Protector';
      case ProductCategory.cable:
        return 'Cable';
      case ProductCategory.powerBank:
        return 'Power Bank';
      case ProductCategory.other:
        return 'Other';
    }
  }
}

class Stock {
  final String id;
  final String productId;
  final String shopId;
  final int quantity;
  final DateTime lastUpdated;
  final String updatedBy;
  final int reservedQuantity;

  const Stock({
    required this.id,
    required this.productId,
    required this.shopId,
    required this.quantity,
    required this.lastUpdated,
    required this.updatedBy,
    this.reservedQuantity = 0,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: json['id'] as String,
      productId: json['productId'] as String,
      shopId: json['shopId'] as String,
      quantity: json['quantity'] as int,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      updatedBy: json['updatedBy'] as String,
      reservedQuantity: json['reservedQuantity'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'shopId': shopId,
      'quantity': quantity,
      'lastUpdated': lastUpdated.toIso8601String(),
      'updatedBy': updatedBy,
      'reservedQuantity': reservedQuantity,
    };
  }

  bool isLowStock(int reorderLevel) => quantity <= reorderLevel;
  int get availableQuantity => quantity - reservedQuantity;

  Stock copyWith({
    String? id,
    String? productId,
    String? shopId,
    int? quantity,
    DateTime? lastUpdated,
    String? updatedBy,
    int? reservedQuantity,
  }) {
    return Stock(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      shopId: shopId ?? this.shopId,
      quantity: quantity ?? this.quantity,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
    );
  }
}

class Sale {
  final String id;
  final String productId;
  final String shopId;
  final String userId;
  final String? customerId;
  final int quantitySold;
  final double unitPrice;
  final double totalPrice;
  final DateTime saleDate;
  final String? customerName;
  final String? customerPhone;
  final PaymentMethod? paymentMethod;
  final String? notes;
  final int loyaltyPointsAwarded;

  const Sale({
    required this.id,
    required this.productId,
    required this.shopId,
    required this.userId,
    this.customerId,
    required this.quantitySold,
    required this.unitPrice,
    required this.totalPrice,
    required this.saleDate,
    this.customerName,
    this.customerPhone,
    this.paymentMethod,
    this.notes,
    this.loyaltyPointsAwarded = 0,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'] as String,
      productId: json['productId'] as String,
      shopId: json['shopId'] as String,
      userId: json['userId'] as String,
      customerId: json['customerId'] as String?,
      quantitySold: json['quantitySold'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      saleDate: DateTime.parse(json['saleDate'] as String),
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      paymentMethod: json['paymentMethod'] != null
          ? PaymentMethod.values.byName(json['paymentMethod'] as String)
          : null,
      notes: json['notes'] as String?,
      loyaltyPointsAwarded: json['loyaltyPointsAwarded'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'shopId': shopId,
      'userId': userId,
      'customerId': customerId,
      'quantitySold': quantitySold,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'saleDate': saleDate.toIso8601String(),
      'customerName': customerName,
      'customerPhone': customerPhone,
      'paymentMethod': paymentMethod?.name,
      'notes': notes,
      'loyaltyPointsAwarded': loyaltyPointsAwarded,
    };
  }
}

enum PaymentMethod { cash, mobileMoney, bankTransfer, card }

extension PaymentMethodX on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.card:
        return 'Card';
    }
  }
}

class Customer {
  final String id;
  final String name;
  final String phone;
  final String email;
  final int loyaltyPoints;
  final DateTime createdAt;
  final DateTime? lastPurchaseAt;
  final String? address;
  final String? notes;
  final bool isActive;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.loyaltyPoints,
    required this.createdAt,
    this.lastPurchaseAt,
    this.address,
    this.notes,
    this.isActive = true,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      loyaltyPoints: json['loyaltyPoints'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastPurchaseAt: json['lastPurchaseAt'] != null
          ? DateTime.parse(json['lastPurchaseAt'] as String)
          : null,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'loyaltyPoints': loyaltyPoints,
      'createdAt': createdAt.toIso8601String(),
      'lastPurchaseAt': lastPurchaseAt?.toIso8601String(),
      'address': address,
      'notes': notes,
      'isActive': isActive,
    };
  }

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    int? loyaltyPoints,
    DateTime? createdAt,
    DateTime? lastPurchaseAt,
    String? address,
    String? notes,
    bool? isActive,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      createdAt: createdAt ?? this.createdAt,
      lastPurchaseAt: lastPurchaseAt ?? this.lastPurchaseAt,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
    );
  }

  // Business logic methods
  Customer addLoyaltyPoints(int points) {
    return copyWith(loyaltyPoints: loyaltyPoints + points);
  }

  Customer useLoyaltyPoints(int points) {
    final newPoints = loyaltyPoints - points;
    if (newPoints < 0) {
      throw Exception('Insufficient loyalty points');
    }
    return copyWith(loyaltyPoints: newPoints);
  }

  bool get canRedeemReward => loyaltyPoints >= 100;
  int get redeemableRewards => loyaltyPoints ~/ 100;

  String get loyaltyTier {
    if (loyaltyPoints >= 1000) return 'Gold';
    if (loyaltyPoints >= 500) return 'Silver';
    if (loyaltyPoints >= 100) return 'Bronze';
    return 'Basic';
  }
}

class PurchaseHistory {
  final String id;
  final String customerId;
  final String saleId;
  final String productId;
  final String shopId;
  final int quantity;
  final double totalAmount;
  final int loyaltyPointsEarned;
  final DateTime purchaseDate;
  final String? notes;

  const PurchaseHistory({
    required this.id,
    required this.customerId,
    required this.saleId,
    required this.productId,
    required this.shopId,
    required this.quantity,
    required this.totalAmount,
    required this.loyaltyPointsEarned,
    required this.purchaseDate,
    this.notes,
  });

  factory PurchaseHistory.fromJson(Map<String, dynamic> json) {
    return PurchaseHistory(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      saleId: json['saleId'] as String,
      productId: json['productId'] as String,
      shopId: json['shopId'] as String,
      quantity: json['quantity'] as int,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      loyaltyPointsEarned: json['loyaltyPointsEarned'] as int,
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'saleId': saleId,
      'productId': productId,
      'shopId': shopId,
      'quantity': quantity,
      'totalAmount': totalAmount,
      'loyaltyPointsEarned': loyaltyPointsEarned,
      'purchaseDate': purchaseDate.toIso8601String(),
      'notes': notes,
    };
  }
}

class TransactionLog {
  final String id;
  final String productId;
  final String shopId;
  final String userId;
  final String? customerId;
  final TransactionType type;
  final int quantity;
  final double value;
  final double discount;
  final DateTime timestamp;
  final String notes;

  const TransactionLog({
    required this.id,
    required this.productId,
    required this.shopId,
    required this.userId,
    this.customerId,
    required this.type,
    required this.quantity,
    required this.value,
    this.discount = 0.0,
    required this.timestamp,
    this.notes = '',
  });

  factory TransactionLog.fromJson(Map<String, dynamic> json) {
    return TransactionLog(
      id: json['id'] as String,
      productId: json['productId'] as String,
      shopId: json['shopId'] as String,
      userId: json['userId'] as String,
      customerId: json['customerId'] as String?,
      type: TransactionType.values.byName(json['type'] as String),
      quantity: json['quantity'] as int,
      value: (json['value'] as num).toDouble(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.parse(json['timestamp'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'shopId': shopId,
      'userId': userId,
      'customerId': customerId,
      'type': type.name,
      'quantity': quantity,
      'value': value,
      'discount': discount,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }
}

enum TransactionType { sale, stockAdded, stockRemoved, stockAdjustment }

class NotificationPreferences {
  final bool lowStockAlerts;
  final bool salesSummaries;
  final bool customerNotifications;
  final bool marketingNotifications;

  const NotificationPreferences({
    required this.lowStockAlerts,
    required this.salesSummaries,
    required this.customerNotifications,
    required this.marketingNotifications,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      lowStockAlerts: json['lowStockAlerts'] as bool? ?? true,
      salesSummaries: json['salesSummaries'] as bool? ?? true,
      customerNotifications: json['customerNotifications'] as bool? ?? true,
      marketingNotifications: json['marketingNotifications'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lowStockAlerts': lowStockAlerts,
      'salesSummaries': salesSummaries,
      'customerNotifications': customerNotifications,
      'marketingNotifications': marketingNotifications,
    };
  }

  NotificationPreferences copyWith({
    bool? lowStockAlerts,
    bool? salesSummaries,
    bool? customerNotifications,
    bool? marketingNotifications,
  }) {
    return NotificationPreferences(
      lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
      salesSummaries: salesSummaries ?? this.salesSummaries,
      customerNotifications:
          customerNotifications ?? this.customerNotifications,
      marketingNotifications:
          marketingNotifications ?? this.marketingNotifications,
    );
  }
}

// AppUser class for Firebase compatibility
class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? shopId;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.shopId,
  });

  factory AppUser.fromUser(User user) {
    return AppUser(
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      shopId: user.shopId,
    );
  }

  User toUser() {
    return User(
      id: id,
      name: name,
      email: email,
      role: role,
      shopId: shopId,
      createdAt: DateTime.now(),
      isActive: true,
    );
  }
}

/// Predefined shop branches for FlyingMarket
class ShopBranches {
  static const List<Map<String, String>> branches = [
    {
      'id': 'tarangire',
      'name': 'Tarangire',
      'location': 'Tarangire National Park Area',
    },
    {'id': 'serengeti', 'name': 'Serengeti', 'location': 'Serengeti Area'},
    {
      'id': 'kilimanjaro',
      'name': 'Kilimanjaro',
      'location': 'Kilimanjaro Region',
    },
    {'id': 'dodoma', 'name': 'Dodoma', 'location': 'Dodoma City'},
    {'id': 'mwenge', 'name': 'Mwenge', 'location': 'Mwenge Market'},
    {'id': 'congo', 'name': 'Congo', 'location': 'Congo Street'},
  ];

  static List<Shop> getDefaultShops() {
    return branches
        .map(
          (branch) => Shop(
            id: branch['id']!,
            name: branch['name']!,
            location: branch['location']!,
            address: '${branch['name']} Branch, ${branch['location']}',
            createdAt: DateTime.now(),
          ),
        )
        .toList();
  }
}
