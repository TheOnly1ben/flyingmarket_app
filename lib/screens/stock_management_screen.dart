import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/business_models.dart';
import '../providers/app_providers.dart';
import '../services/theme_service.dart';
import '../utils/error_handler.dart';

class StockManagementScreen extends ConsumerStatefulWidget {
  const StockManagementScreen({super.key});

  @override
  ConsumerState<StockManagementScreen> createState() =>
      _StockManagementScreenState();
}

class _StockManagementScreenState extends ConsumerState<StockManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedShopId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final shops = ref.watch(shopsProvider);
    final products = ref.watch(productsProvider);
    final stockData = ref.watch(stockProvider);

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to manage stock')),
      );
    }

    // Determine which shops the user can manage
    final managedShops = currentUser.role == UserRole.admin
        ? shops
        : shops.where((shop) => shop.id == currentUser.shopId).toList();

    // Set default shop if not selected
    if (_selectedShopId == null && managedShops.isNotEmpty) {
      _selectedShopId = currentUser.role == UserRole.admin
          ? managedShops.first.id
          : currentUser.shopId;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('📦 Stock Management'),
        backgroundColor: context.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go(
              currentUser.role == UserRole.admin ? '/admin' : '/worker',
            );
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Current Stock', icon: Icon(Icons.inventory)),
            Tab(text: 'Add Stock', icon: Icon(Icons.add_box)),
            Tab(text: 'Stock History', icon: Icon(Icons.history)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filters and Search
          Container(
            padding: const EdgeInsets.all(16),
            color: context.backgroundColor,
            child: Column(
              children: [
                // Shop selector (for admin)
                if (currentUser.role == UserRole.admin) ...[
                  Row(
                    children: [
                      const Icon(Icons.store),
                      const SizedBox(width: 8),
                      const Text(
                        'Shop:',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedShopId,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          items: managedShops.map((shop) {
                            return DropdownMenuItem(
                              value: shop.id,
                              child: Text(shop.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedShopId = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: context.cardColor,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCurrentStockTab(products, stockData),
                _buildAddStockTab(products),
                _buildStockHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStockTab(List<Product> products, List<Stock> stockData) {
    if (_selectedShopId == null) {
      return const Center(child: Text('Please select a shop'));
    }

    // Filter stock for selected shop
    final shopStock = stockData
        .where((stock) => stock.shopId == _selectedShopId)
        .toList();

    // Filter by search query
    final filteredStock = _searchQuery.isEmpty
        ? shopStock
        : shopStock.where((stock) {
            final product = products.firstWhere(
              (p) => p.id == stock.productId,
              orElse: () => Product(
                id: '',
                name: 'Unknown Product',
                category: ProductCategory.phone,
                price: 0,
                createdAt: DateTime.now(),
              ),
            );
            return product.name.toLowerCase().contains(_searchQuery) ||
                product.category.displayName.toLowerCase().contains(
                  _searchQuery,
                );
          }).toList();

    if (filteredStock.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No stock found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty
                  ? 'Add some products to get started'
                  : 'Try a different search term',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    // Sort by stock level (low stock first)
    filteredStock.sort((a, b) {
      if (a.quantity <= 5 && b.quantity > 5) return -1;
      if (a.quantity > 5 && b.quantity <= 5) return 1;
      return a.quantity.compareTo(b.quantity);
    });

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(stockProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredStock.length,
        itemBuilder: (context, index) {
          final stock = filteredStock[index];
          final product = products.firstWhere(
            (p) => p.id == stock.productId,
            orElse: () => Product(
              id: '',
              name: 'Unknown Product',
              category: ProductCategory.phone,
              price: 0,
              createdAt: DateTime.now(),
            ),
          );
          return _buildStockCard(stock, product);
        },
      ),
    );
  }

  Widget _buildStockCard(Stock stock, Product product) {
    final isLowStock = stock.quantity <= 5;
    final isCriticalStock = stock.quantity <= 2;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isCriticalStock
              ? Border.all(color: Colors.red, width: 2)
              : isLowStock
              ? Border.all(color: Colors.orange, width: 1)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Product image placeholder
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: context.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.phone_android,
                      color: context.primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Product info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          product.category.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.subtitleColor,
                          ),
                        ),
                        Text(
                          'TZS ${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stock quantity
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isCriticalStock
                              ? Colors.red
                              : isLowStock
                              ? Colors.orange
                              : Colors.green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${stock.quantity}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'in stock',
                        style: TextStyle(
                          fontSize: 10,
                          color: context.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Stock status and actions
              const SizedBox(height: 12),
              Row(
                children: [
                  // Stock status
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          isCriticalStock
                              ? Icons.warning
                              : isLowStock
                              ? Icons.warning_amber
                              : Icons.check_circle,
                          color: isCriticalStock
                              ? Colors.red
                              : isLowStock
                              ? Colors.orange
                              : Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isCriticalStock
                              ? 'Critical Stock'
                              : isLowStock
                              ? 'Low Stock'
                              : 'Good Stock',
                          style: TextStyle(
                            fontSize: 12,
                            color: isCriticalStock
                                ? Colors.red
                                : isLowStock
                                ? Colors.orange
                                : Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Action buttons
                  Row(
                    children: [
                      IconButton(
                        onPressed: () =>
                            _showAdjustStockDialog(stock, product, false),
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.red,
                        tooltip: 'Remove Stock',
                      ),
                      IconButton(
                        onPressed: () =>
                            _showAdjustStockDialog(stock, product, true),
                        icon: const Icon(Icons.add_circle_outline),
                        color: Colors.green,
                        tooltip: 'Add Stock',
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddStockTab(List<Product> products) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Stock',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select products to add stock. You can add multiple products at once.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showBulkAddStockDialog(products),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Bulk Add Stock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick add for existing products
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Add',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...products.map((product) => _buildQuickAddTile(product)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddTile(Product product) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: context.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.phone_android, color: context.primaryColor, size: 20),
      ),
      title: Text(product.name),
      subtitle: Text(
        '${product.category} • TZS ${product.price.toStringAsFixed(2)}',
      ),
      trailing: ElevatedButton(
        onPressed: () => _showQuickAddDialog(product),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(60, 32),
        ),
        child: const Text('Add', style: TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _buildStockHistoryTab() {
    final transactions = ref.watch(transactionProvider);

    // Filter stock-related transactions for the selected shop
    final stockTransactions = transactions.where((transaction) {
      return transaction.shopId == _selectedShopId &&
          (transaction.type == TransactionType.stockAdded ||
              transaction.type == TransactionType.stockRemoved ||
              transaction.type == TransactionType.stockAdjustment);
    }).toList();

    stockTransactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (stockTransactions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No stock history found', style: TextStyle(fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: stockTransactions.length,
      itemBuilder: (context, index) {
        final transaction = stockTransactions[index];
        return _buildHistoryCard(transaction);
      },
    );
  }

  Widget _buildHistoryCard(TransactionLog transaction) {
    final product = ref
        .read(dataServiceProvider)
        .getProductById(transaction.productId);
    final isAddition = transaction.type == TransactionType.stockAdded;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAddition ? Colors.green : Colors.red,
          child: Icon(
            isAddition ? Icons.add : Icons.remove,
            color: Colors.white,
          ),
        ),
        title: Text(product?.name ?? 'Unknown Product'),
        subtitle: Text(
          '${isAddition ? '+' : '-'}${transaction.quantity} items\n'
          '${transaction.timestamp.day}/${transaction.timestamp.month}/${transaction.timestamp.year} '
          '${transaction.timestamp.hour}:${transaction.timestamp.minute.toString().padLeft(2, '0')}',
        ),
        trailing: transaction.notes.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showNotesDialog(transaction.notes),
              )
            : null,
      ),
    );
  }

  void _showAdjustStockDialog(Stock stock, Product product, bool isAddition) {
    final quantityController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${isAddition ? 'Add' : 'Remove'} Stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Product: ${product.name}'),
            Text('Current Stock: ${stock.quantity}'),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity to ${isAddition ? 'add' : 'remove'}',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity != null && quantity > 0) {
                await _adjustStock(
                  stock,
                  product,
                  isAddition ? quantity : -quantity,
                  notesController.text,
                );
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showQuickAddDialog(Product product) {
    final quantityController = TextEditingController(text: '10');
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Stock: ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity to add',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity != null && quantity > 0) {
                // Create or get existing stock
                final existingStock = ref
                    .read(stockProvider.notifier)
                    .getStockForProduct(product.id, _selectedShopId!);

                if (existingStock != null) {
                  await _adjustStock(
                    existingStock,
                    product,
                    quantity,
                    notesController.text,
                  );
                } else {
                  // Create new stock entry
                  await _createNewStock(
                    product,
                    quantity,
                    notesController.text,
                  );
                }

                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Add Stock'),
          ),
        ],
      ),
    );
  }

  void _showBulkAddStockDialog(List<Product> products) {
    // This would be a more complex dialog for adding multiple products
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bulk Add Stock'),
        content: const Text('Bulk stock addition feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showNotesDialog(String notes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Transaction Notes'),
        content: Text(notes),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _adjustStock(
    Stock stock,
    Product product,
    int adjustment,
    String notes,
  ) async {
    try {
      final dataService = ref.read(dataServiceProvider);
      final currentUser = ref.read(currentUserProvider)!;

      // Update stock
      await dataService.updateStock(product.id, stock.shopId, adjustment);

      // Create transaction log
      final transaction = TransactionLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: product.id,
        shopId: stock.shopId,
        userId: currentUser.id,
        type: adjustment > 0
            ? TransactionType.stockAdded
            : TransactionType.stockRemoved,
        quantity: adjustment.abs(),
        value: 0,
        timestamp: DateTime.now(),
        notes: notes,
      );

      await dataService.createTransaction(transaction);

      // Refresh data
      ref.invalidate(stockProvider);
      ref.invalidate(transactionProvider);

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          'Stock ${adjustment > 0 ? 'added' : 'removed'} successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to update stock: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _createNewStock(
    Product product,
    int quantity,
    String notes,
  ) async {
    try {
      final dataService = ref.read(dataServiceProvider);
      final currentUser = ref.read(currentUserProvider)!;

      // Create new stock entry
      final stock = Stock(
        id: '${product.id}_${_selectedShopId}_${DateTime.now().millisecondsSinceEpoch}',
        productId: product.id,
        shopId: _selectedShopId!,
        quantity: quantity,
        lastUpdated: DateTime.now(),
        updatedBy: currentUser.id,
      );

      await dataService.createStock(stock);

      // Create transaction log
      final transaction = TransactionLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: product.id,
        shopId: _selectedShopId!,
        userId: currentUser.id,
        type: TransactionType.stockAdded,
        quantity: quantity,
        value: 0,
        timestamp: DateTime.now(),
        notes: notes,
      );

      await dataService.createTransaction(transaction);

      // Refresh data
      ref.invalidate(stockProvider);
      ref.invalidate(transactionProvider);

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(context, 'Stock added successfully');
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to add stock: ${e.toString()}',
        );
      }
    }
  }
}
