import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/app_providers.dart';
import '../services/data_service.dart';
import '../models/business_models.dart' as models;

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  String? _selectedShopId;
  models.TransactionType? _selectedType;
  DateTime? _startDate;
  DateTime? _endDate;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1); // Start of current month
    _endDate = now;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionProvider);
    final shops = ref.watch(shopsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final dataService = ref.read(dataServiceProvider);

    // Filter transactions based on user role and filters
    List<models.TransactionLog> filteredTransactions = transactions
        .cast<models.TransactionLog>()
        .toList();

    // Role-based filtering
    if (currentUser?.role == models.UserRole.worker &&
        currentUser?.shopId != null) {
      filteredTransactions = filteredTransactions
          .where((t) => t.shopId == currentUser!.shopId)
          .toList();
    }

    // Apply filters
    if (_selectedShopId != null) {
      filteredTransactions = filteredTransactions
          .where((t) => t.shopId == _selectedShopId)
          .toList();
    }

    if (_selectedType != null) {
      filteredTransactions = filteredTransactions
          .where((t) => t.type == _selectedType)
          .toList();
    }

    if (_startDate != null && _endDate != null) {
      filteredTransactions = filteredTransactions
          .where(
            (t) =>
                t.timestamp.isAfter(_startDate!) &&
                t.timestamp.isBefore(_endDate!),
          )
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      filteredTransactions = filteredTransactions.where((t) {
        final product = dataService.getProductById(t.productId);
        final shop = dataService.getShopById(t.shopId);
        return (product?.name.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ??
                false) ||
            (shop?.name.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false) ||
            t.notes.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Sort by date (newest first)
    filteredTransactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go(
              currentUser?.role.name == 'admin' ? '/admin' : '/worker',
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            tooltip: 'Record Sale',
            onPressed: () => context.go('/sales-record'),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context, shops, currentUser),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildSummaryItem(
                  'Total Transactions',
                  '${filteredTransactions.length}',
                  Icons.receipt_long,
                  Colors.blue,
                ),
                const SizedBox(width: 16),
                _buildSummaryItem(
                  'Sales',
                  '${filteredTransactions.where((t) => t.type == models.TransactionType.sale).length}',
                  Icons.point_of_sale,
                  Colors.green,
                ),
                const SizedBox(width: 16),
                _buildSummaryItem(
                  'Stock Changes',
                  '${filteredTransactions.where((t) => t.type != models.TransactionType.sale).length}',
                  Icons.inventory,
                  Colors.orange,
                ),
              ],
            ),
          ),

          // Active Filters
          if (_hasActiveFilters()) _buildActiveFilters(),

          // Transaction List
          Expanded(
            child: filteredTransactions.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      return _buildTransactionCard(transaction, dataService);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: currentUser?.role == models.UserRole.admin
          ? FloatingActionButton(
              onPressed: () => _showAddTransactionDialog(context),
              backgroundColor: const Color(0xFF1976D2),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.blue[50],
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const Text(
              'Active filters: ',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            if (_selectedShopId != null) ...[
              Chip(
                label: Text(
                  ref
                          .read(dataServiceProvider)
                          .getShopById(_selectedShopId!)
                          ?.name ??
                      'Unknown',
                ),
                onDeleted: () => setState(() => _selectedShopId = null),
                backgroundColor: Colors.blue[100],
              ),
              const SizedBox(width: 8),
            ],
            if (_selectedType != null) ...[
              Chip(
                label: Text(_getTransactionTypeLabel(_selectedType!)),
                onDeleted: () => setState(() => _selectedType = null),
                backgroundColor: Colors.green[100],
              ),
              const SizedBox(width: 8),
            ],
            if (_searchQuery.isNotEmpty) ...[
              Chip(
                label: Text('Search: $_searchQuery'),
                onDeleted: () => setState(() => _searchQuery = ''),
                backgroundColor: Colors.orange[100],
              ),
              const SizedBox(width: 8),
            ],
            TextButton(
              onPressed: _clearAllFilters,
              child: const Text('Clear All'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No transactions found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters or search criteria',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(
    models.TransactionLog transaction,
    DataService dataService,
  ) {
    final product = dataService.getProductById(transaction.productId);
    final shop = dataService.getShopById(transaction.shopId);
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    Color typeColor;
    IconData typeIcon;

    switch (transaction.type) {
      case models.TransactionType.sale:
        typeColor = Colors.green;
        typeIcon = Icons.point_of_sale;
        break;
      case models.TransactionType.stockAdded:
        typeColor = Colors.blue;
        typeIcon = Icons.add_box;
        break;
      case models.TransactionType.stockRemoved:
        typeColor = Colors.red;
        typeIcon = Icons.remove_circle;
        break;
      case models.TransactionType.stockAdjustment:
        typeColor = Colors.orange;
        typeIcon = Icons.tune;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _showTransactionDetails(transaction, dataService),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(typeIcon, color: typeColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product?.name ?? 'Unknown Product',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          shop?.name ?? 'Unknown Shop',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: typeColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getTransactionTypeLabel(transaction.type),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(transaction.timestamp),
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Text(
                          'Quantity: ',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '${transaction.quantity}',
                          style: TextStyle(
                            color:
                                transaction.type == models.TransactionType.sale
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (transaction.value > 0) ...[
                    Text(
                      'Value: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      currencyFormat.format(transaction.value),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ],
              ),
              if (transaction.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    transaction.notes,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getTransactionTypeLabel(models.TransactionType type) {
    switch (type) {
      case models.TransactionType.sale:
        return 'Sale';
      case models.TransactionType.stockAdded:
        return 'Stock Added';
      case models.TransactionType.stockRemoved:
        return 'Stock Removed';
      case models.TransactionType.stockAdjustment:
        return 'Adjustment';
    }
  }

  void _showTransactionDetails(
    models.TransactionLog transaction,
    DataService dataService,
  ) {
    final product = dataService.getProductById(transaction.productId);
    final shop = dataService.getShopById(transaction.shopId);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              transaction.type == models.TransactionType.sale
                  ? Icons.point_of_sale
                  : transaction.type == models.TransactionType.stockAdded
                  ? Icons.add_circle
                  : transaction.type == models.TransactionType.stockRemoved
                  ? Icons.remove_circle
                  : Icons.tune,
              color: transaction.type == models.TransactionType.sale
                  ? Colors.green
                  : transaction.type == models.TransactionType.stockAdded
                  ? Colors.blue
                  : transaction.type == models.TransactionType.stockRemoved
                  ? Colors.red
                  : Colors.orange,
            ),
            const SizedBox(width: 8),
            Text(_getTransactionTypeLabel(transaction.type)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Product', product?.name ?? 'Unknown Product'),
              _buildDetailRow('Shop', shop?.name ?? 'Unknown Shop'),
              _buildDetailRow('Quantity', '${transaction.quantity}'),
              _buildDetailRow(
                'Date',
                DateFormat(
                  'MMM dd, yyyy - hh:mm a',
                ).format(transaction.timestamp),
              ),
              _buildDetailRow('User', transaction.userId),
              if (transaction.notes.isNotEmpty)
                _buildDetailRow('Notes', transaction.notes),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedShopId != null ||
        _selectedType != null ||
        _searchQuery.isNotEmpty;
  }

  void _clearAllFilters() {
    setState(() {
      _selectedShopId = null;
      _selectedType = null;
      _searchQuery = '';
    });
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Transactions'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Enter product name, shop name, or notes...',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (value) {
            setState(() {
              _searchQuery = value;
            });
            Navigator.of(context).pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(
    BuildContext context,
    List<models.Shop> shops,
    models.User? currentUser,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Transactions'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Shop filter (only for admin)
              if (currentUser?.role == models.UserRole.admin) ...[
                const Text(
                  'Shop:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                DropdownButton<String>(
                  value: _selectedShopId,
                  isExpanded: true,
                  hint: const Text('All Shops'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All Shops'),
                    ),
                    ...shops.map(
                      (shop) => DropdownMenuItem(
                        value: shop.id,
                        child: Text(shop.name),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _selectedShopId = value),
                ),
                const SizedBox(height: 16),
              ],

              // Transaction type filter
              const Text(
                'Transaction Type:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              DropdownButton<models.TransactionType>(
                value: _selectedType,
                isExpanded: true,
                hint: const Text('All Types'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All Types')),
                  ...models.TransactionType.values.map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(_getTransactionTypeLabel(type)),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _selectedType = value),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    // This would be a complex dialog for manually adding transactions
    // For now, show a simple message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Manual transaction entry coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
