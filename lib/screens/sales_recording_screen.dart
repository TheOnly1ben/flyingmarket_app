import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/business_models.dart';
import '../providers/app_providers.dart';
import '../services/analytics_service.dart';
import '../services/customer_service.dart';
import '../services/theme_service.dart';
import '../utils/error_handler.dart';

class SalesRecordingScreen extends ConsumerStatefulWidget {
  const SalesRecordingScreen({super.key});

  @override
  ConsumerState<SalesRecordingScreen> createState() =>
      _SalesRecordingScreenState();
}

class _SalesRecordingScreenState extends ConsumerState<SalesRecordingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _discountController = TextEditingController();
  final _notesController = TextEditingController();

  Product? _selectedProduct;
  Customer? _selectedCustomer;
  bool _isProcessingSale = false;
  double _discount = 0.0;
  int _quantity = 1;

  @override
  void dispose() {
    _quantityController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _selectedProduct = null;
      _selectedCustomer = null;
      _quantity = 1;
      _discount = 0.0;
      _quantityController.text = '1';
      _discountController.clear();
      _notesController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final productsAsync = ref.watch(productsProvider);
    final customersAsync = ref.watch(customersStreamProvider);

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to record sales')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 Record Sale'),
        backgroundColor: context.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final currentUser = ref.read(currentUserProvider);
            if (currentUser != null) {
              context.go(
                currentUser.role.name == 'admin' ? '/admin' : '/worker',
              );
            } else {
              context.go('/login');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Transaction History',
            onPressed: () => context.go('/transactions'),
          ),
        ],
      ),
      body: _isProcessingSale
          ? const LoadingIndicator(message: 'Processing sale...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sale Summary Card
                    _buildSaleSummaryCard(),
                    const SizedBox(height: 24),

                    // Product Selection
                    _buildProductSelection(productsAsync, currentUser),
                    const SizedBox(height: 20),

                    // Quantity Input
                    _buildQuantityInput(),
                    const SizedBox(height: 20),

                    // Customer Selection (Optional)
                    _buildCustomerSelection(customersAsync),
                    const SizedBox(height: 20),

                    // Discount Input
                    _buildDiscountInput(),
                    const SizedBox(height: 20),

                    // Notes Input
                    _buildNotesInput(),
                    const SizedBox(height: 32),

                    // Process Sale Button
                    _buildProcessSaleButton(),
                    const SizedBox(height: 16),

                    // Cancel Button
                    _buildCancelButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSaleSummaryCard() {
    final subtotal = _selectedProduct != null
        ? _selectedProduct!.price * _quantity
        : 0.0;
    final discountAmount = subtotal * (_discount / 100);
    final total = subtotal - discountAmount;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [context.primaryColor.withOpacity(0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt_long, color: context.primaryColor, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Sale Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 20),
            _buildSummaryRow(
              'Product:',
              _selectedProduct?.name ?? 'None selected',
            ),
            _buildSummaryRow('Quantity:', '$_quantity items'),
            _buildSummaryRow(
              'Unit Price:',
              'TZS ${_selectedProduct?.price.toStringAsFixed(2) ?? '0.00'}',
            ),
            _buildSummaryRow('Subtotal:', 'TZS ${subtotal.toStringAsFixed(2)}'),
            if (_discount > 0) ...[
              _buildSummaryRow(
                'Discount (${_discount.toStringAsFixed(1)}%):',
                '-TZS ${discountAmount.toStringAsFixed(2)}',
                isDiscount: true,
              ),
            ],
            const Divider(height: 16),
            _buildSummaryRow(
              'Total:',
              'TZS ${total.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: context.subtitleColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isDiscount
                  ? Colors.red
                  : isTotal
                  ? context.primaryColor
                  : context.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSelection(List<Product> products, User? currentUser) {
    // Filter products available in current user's shop
    final availableProducts = products.where((product) {
      final stock = ref
          .read(dataServiceProvider)
          .getStockForProduct(product.id, currentUser?.shopId ?? '');
      return stock != null && stock.quantity > 0;
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Product',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (availableProducts.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No products available for sale in your shop. Please add stock first.',
                        style: TextStyle(color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              )
            else
              DropdownButtonFormField<Product>(
                initialValue: _selectedProduct,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2),
                ),
                hint: const Text('Choose a product to sell'),
                items: availableProducts.map((product) {
                  final stock = ref
                      .read(dataServiceProvider)
                      .getStockForProduct(
                        product.id,
                        currentUser?.shopId ?? '',
                      );
                  return DropdownMenuItem(
                    value: product,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'TZS ${product.price.toStringAsFixed(2)} • Stock: ${stock?.quantity ?? 0}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (product) {
                  setState(() {
                    _selectedProduct = product;
                    _quantity = 1;
                    _quantityController.text = '1';
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a product';
                  }
                  return null;
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityInput() {
    final maxStock = _selectedProduct != null
        ? ref
                  .read(dataServiceProvider)
                  .getStockForProduct(
                    _selectedProduct!.id,
                    ref.read(currentUserProvider)?.shopId ?? '',
                  )
                  ?.quantity ??
              0
        : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quantity ${maxStock > 0 ? '(Max: $maxStock)' : ''}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: _quantity > 1
                      ? () {
                          setState(() {
                            _quantity--;
                            _quantityController.text = _quantity.toString();
                          });
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red.withOpacity(0.1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      suffixText: 'items',
                    ),
                    onChanged: (value) {
                      final qty = int.tryParse(value) ?? 1;
                      setState(() {
                        _quantity = qty.clamp(1, maxStock);
                      });
                    },
                    validator: (value) {
                      final qty = int.tryParse(value ?? '');
                      if (qty == null || qty < 1) {
                        return 'Please enter a valid quantity';
                      }
                      if (qty > maxStock) {
                        return 'Not enough stock (available: $maxStock)';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: _quantity < maxStock
                      ? () {
                          setState(() {
                            _quantity++;
                            _quantityController.text = _quantity.toString();
                          });
                        }
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.green.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSelection(AsyncValue<List<Customer>> customersAsync) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Customer (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            customersAsync.when(
              data: (customers) {
                return DropdownButtonFormField<Customer>(
                  initialValue: _selectedCustomer,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  hint: const Text('Select customer (optional)'),
                  items: [
                    const DropdownMenuItem<Customer>(
                      value: null,
                      child: Text('Walk-in Customer'),
                    ),
                    ...customers.map((customer) {
                      return DropdownMenuItem(
                        value: customer,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: _getLoyaltyTierColor(
                                customer.loyaltyTier,
                              ),
                              child: Text(
                                customer.name[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(customer.name),
                                  Text(
                                    '${customer.loyaltyTier} • ${customer.loyaltyPoints} pts',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  onChanged: (customer) {
                    setState(() {
                      _selectedCustomer = customer;
                    });
                  },
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (error, stack) => Text('Error loading customers: $error'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountInput() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discount (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _discountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.local_offer),
                suffixText: '%',
                hintText: '0',
              ),
              onChanged: (value) {
                final discount = double.tryParse(value) ?? 0.0;
                setState(() {
                  _discount = discount.clamp(0.0, 100.0);
                });
              },
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final discount = double.tryParse(value);
                  if (discount == null || discount < 0 || discount > 100) {
                    return 'Discount must be between 0 and 100%';
                  }
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesInput() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notes (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
                hintText: 'Add any additional notes about this sale...',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessSaleButton() {
    final canProcessSale = _selectedProduct != null && _quantity > 0;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: canProcessSale ? _processSale : null,
        icon: const Icon(Icons.point_of_sale),
        label: const Text(
          'Process Sale',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.cancel_outlined),
        label: const Text('Cancel'),
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Color _getLoyaltyTierColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'gold':
        return Colors.amber;
      case 'silver':
        return Colors.grey;
      case 'bronze':
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }

  Future<void> _processSale() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isProcessingSale = true;
    });

    try {
      final currentUser = ref.read(currentUserProvider)!;
      final dataService = ref.read(dataServiceProvider);
      final analyticsService = ref.read(analyticsServiceProvider);
      final customerService = ref.read(customerServiceProvider);

      // Calculate totals
      final subtotal = _selectedProduct!.price * _quantity;
      final discountAmount = subtotal * (_discount / 100);
      final total = subtotal - discountAmount;

      // Create transaction
      final transaction = TransactionLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: _selectedProduct!.id,
        shopId: currentUser.shopId!,
        userId: currentUser.id,
        customerId: _selectedCustomer?.id,
        type: TransactionType.sale,
        quantity: _quantity,
        value: total,
        discount: _discount,
        timestamp: DateTime.now(),
        notes: _notesController.text.trim(),
      );

      // Process the sale
      await dataService.createTransaction(transaction);

      // Update stock
      await dataService.updateStock(
        _selectedProduct!.id,
        currentUser.shopId!,
        -_quantity, // Decrease stock
      );

      // Update customer loyalty points if customer is selected
      if (_selectedCustomer != null) {
        final loyaltyPoints = (total / 1000).floor(); // 1 point per 1000 TZS
        await customerService.addLoyaltyPoints(
          _selectedCustomer!.id,
          loyaltyPoints,
        );
      }

      // Update analytics
      analyticsService.recordSale(transaction);

      // Show success dialog
      if (mounted) {
        await _showSaleSuccessDialog(transaction, total);
        // Removed automatic context.pop() - let user choose in dialog
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to process sale: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingSale = false;
        });
      }
    }
  }

  Future<void> _showSaleSuccessDialog(
    TransactionLog transaction,
    double total,
  ) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sale Completed!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total: TZS ${total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildReceiptRow('Product:', _selectedProduct!.name),
                  _buildReceiptRow('Quantity:', '$_quantity items'),
                  _buildReceiptRow(
                    'Customer:',
                    _selectedCustomer?.name ?? 'Walk-in',
                  ),
                  if (_discount > 0)
                    _buildReceiptRow(
                      'Discount:',
                      '${_discount.toStringAsFixed(1)}%',
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Print Receipt'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetForm();
            },
            child: const Text('New Sale'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.pop(); // Return to dashboard
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
