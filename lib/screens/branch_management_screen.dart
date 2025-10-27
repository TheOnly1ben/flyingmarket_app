import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/business_models.dart';
import '../providers/app_providers.dart';
import '../services/theme_service.dart';
import '../utils/error_handler.dart';

class BranchManagementScreen extends ConsumerStatefulWidget {
  const BranchManagementScreen({super.key});

  @override
  ConsumerState<BranchManagementScreen> createState() =>
      _BranchManagementScreenState();
}

class _BranchManagementScreenState extends ConsumerState<BranchManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shops = ref.watch(shopsProvider);
    final users = ref.watch(usersProvider);
    final sales = ref.watch(salesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏪 Branch Management'),
        backgroundColor: context.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin'),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'All Branches', icon: Icon(Icons.store)),
            Tab(text: 'Add Branch', icon: Icon(Icons.add_business)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showPerformanceReport(shops, sales),
            icon: const Icon(Icons.analytics),
            tooltip: 'Performance Report',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar (only for first tab)
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, child) {
              return _tabController.index == 0
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      color: context.backgroundColor,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search branches...',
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
                    )
                  : const SizedBox.shrink();
            },
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBranchListTab(shops, users, sales),
                _buildAddBranchTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchListTab(
    List<Shop> shops,
    List<User> users,
    List<Sale> sales,
  ) {
    // Filter shops based on search
    var filteredShops = shops;
    if (_searchQuery.isNotEmpty) {
      filteredShops = shops.where((shop) {
        return shop.name.toLowerCase().contains(_searchQuery) ||
            shop.location.toLowerCase().contains(_searchQuery) ||
            shop.address.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    if (filteredShops.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchQuery.isNotEmpty ? Icons.search_off : Icons.store_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No branches match your search'
                  : 'No branches found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Try adjusting your search terms'
                  : 'Add your first branch to get started',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh data
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredShops.length,
        itemBuilder: (context, index) {
          final shop = filteredShops[index];
          return _buildBranchCard(shop, users, sales);
        },
      ),
    );
  }

  Widget _buildBranchCard(Shop shop, List<User> users, List<Sale> sales) {
    final shopWorkers = users
        .where((u) => u.shopId == shop.id && u.role == UserRole.worker)
        .toList();
    final shopSales = sales.where((s) => s.shopId == shop.id).toList();
    final totalRevenue = shopSales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalPrice,
    );
    final todaySales = shopSales
        .where(
          (s) =>
              s.saleDate.day == DateTime.now().day &&
              s.saleDate.month == DateTime.now().month &&
              s.saleDate.year == DateTime.now().year,
        )
        .length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Branch icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: context.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.store,
                    color: context.primaryColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),

                // Branch info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: context.subtitleColor,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              shop.location,
                              style: TextStyle(
                                fontSize: 14,
                                color: context.subtitleColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (shop.phoneNumber != null) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.phone,
                              size: 16,
                              color: context.subtitleColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              shop.phoneNumber!,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Status indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: shop.isActive ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    shop.isActive ? 'Active' : 'Inactive',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Quick stats
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Workers',
                    '${shopWorkers.length}',
                    Icons.people,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Today Sales',
                    '$todaySales',
                    Icons.today,
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Revenue',
                    'TZS ${totalRevenue.toStringAsFixed(0)}',
                    Icons.monetization_on,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _showBranchDetails(shop, shopWorkers, shopSales),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text(
                      'View Details',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _showWorkerManagement(shop, shopWorkers, users),
                    icon: const Icon(Icons.group, size: 16),
                    label: const Text(
                      'Workers',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showEditBranchDialog(shop),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: color.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

  Widget _buildAddBranchTab() {
    return const AddBranchForm();
  }

  void _showBranchDetails(Shop shop, List<User> workers, List<Sale> sales) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) =>
          BranchDetailsSheet(shop: shop, workers: workers, sales: sales),
    );
  }

  void _showWorkerManagement(
    Shop shop,
    List<User> shopWorkers,
    List<User> allUsers,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => WorkerManagementSheet(
        shop: shop,
        shopWorkers: shopWorkers,
        allUsers: allUsers,
      ),
    );
  }

  void _showEditBranchDialog(Shop shop) {
    showDialog(
      context: context,
      builder: (context) => EditBranchDialog(shop: shop),
    );
  }

  void _showPerformanceReport(List<Shop> shops, List<Sale> sales) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => PerformanceReportSheet(shops: shops, sales: sales),
    );
  }
}

class AddBranchForm extends ConsumerStatefulWidget {
  const AddBranchForm({super.key});

  @override
  ConsumerState<AddBranchForm> createState() => _AddBranchFormState();
}

class _AddBranchFormState extends ConsumerState<AddBranchForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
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
                      'Branch Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Branch Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Branch Name *',
                        hintText: 'e.g., Downtown Store',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.store),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a branch name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Location
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location *',
                        hintText: 'e.g., Dar es Salaam, Kinondoni',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a location';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Address
                    TextFormField(
                      controller: _addressController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Full Address *',
                        hintText: 'Enter the complete address...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.home),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Phone Number
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number (Optional)',
                        hintText: '+255 XXX XXX XXX',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          // Basic phone validation
                          if (!RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(value)) {
                            return 'Please enter a valid phone number';
                          }
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveBranch,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isLoading ? 'Saving...' : 'Save Branch',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBranch() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final shop = Shop(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        address: _addressController.text.trim(),
        createdAt: DateTime.now(),
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
      );

      await ref.read(shopsProvider.notifier).addShop(shop);

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          'Branch "${shop.name}" added successfully',
        );

        // Clear form
        _nameController.clear();
        _locationController.clear();
        _addressController.clear();
        _phoneController.clear();
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to add branch: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

class BranchDetailsSheet extends ConsumerWidget {
  final Shop shop;
  final List<User> workers;
  final List<Sale> sales;

  const BranchDetailsSheet({
    super.key,
    required this.shop,
    required this.workers,
    required this.sales,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocks = ref
        .watch(stockProvider)
        .where((s) => s.shopId == shop.id)
        .toList();
    final totalRevenue = sales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalPrice,
    );
    final todaySales = sales
        .where(
          (s) =>
              s.saleDate.day == DateTime.now().day &&
              s.saleDate.month == DateTime.now().month &&
              s.saleDate.year == DateTime.now().year,
        )
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.store,
                  color: Theme.of(context).primaryColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      shop.location,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Quick Stats
          Row(
            children: [
              Expanded(
                child: _buildDetailCard(
                  'Total Revenue',
                  'TZS ${totalRevenue.toStringAsFixed(2)}',
                  Icons.monetization_on,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDetailCard(
                  'Today Sales',
                  '${todaySales.length}',
                  Icons.today,
                  Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDetailCard(
                  'Workers',
                  '${workers.length}',
                  Icons.people,
                  Colors.purple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDetailCard(
                  'Stock Items',
                  '${stocks.length}',
                  Icons.inventory,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Branch Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Branch Information',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('Address:', shop.address),
                  if (shop.phoneNumber != null)
                    _buildDetailRow('Phone:', shop.phoneNumber!),
                  _buildDetailRow(
                    'Status:',
                    shop.isActive ? 'Active' : 'Inactive',
                  ),
                  _buildDetailRow(
                    'Created:',
                    '${shop.createdAt.day}/${shop.createdAt.month}/${shop.createdAt.year}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Workers List
          const Text(
            'Assigned Workers',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: workers.isEmpty
                ? const Center(
                    child: Text('No workers assigned to this branch'),
                  )
                : ListView.builder(
                    itemCount: workers.length,
                    itemBuilder: (context, index) {
                      final worker = workers[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            worker.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(worker.name),
                        subtitle: Text(worker.email),
                        trailing: Icon(
                          worker.isActive ? Icons.check_circle : Icons.cancel,
                          color: worker.isActive ? Colors.green : Colors.red,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
            textAlign: TextAlign.center,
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
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class WorkerManagementSheet extends ConsumerStatefulWidget {
  final Shop shop;
  final List<User> shopWorkers;
  final List<User> allUsers;

  const WorkerManagementSheet({
    super.key,
    required this.shop,
    required this.shopWorkers,
    required this.allUsers,
  });

  @override
  ConsumerState<WorkerManagementSheet> createState() =>
      _WorkerManagementSheetState();
}

class _WorkerManagementSheetState extends ConsumerState<WorkerManagementSheet> {
  @override
  Widget build(BuildContext context) {
    final unassignedWorkers = widget.allUsers
        .where((u) => u.role == UserRole.worker && u.shopId == null)
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Workers - ${widget.shop.name}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Assigned Workers
          const Text(
            'Assigned Workers',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (widget.shopWorkers.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No workers assigned to this branch'),
              ),
            )
          else
            ...widget.shopWorkers.map(
              (worker) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      worker.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(worker.name),
                  subtitle: Text(worker.email),
                  trailing: IconButton(
                    onPressed: () => _unassignWorker(worker),
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    tooltip: 'Remove from branch',
                  ),
                ),
              ),
            ),

          const SizedBox(height: 20),

          // Available Workers
          const Text(
            'Available Workers',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: unassignedWorkers.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No unassigned workers available'),
                    ),
                  )
                : ListView.builder(
                    itemCount: unassignedWorkers.length,
                    itemBuilder: (context, index) {
                      final worker = unassignedWorkers[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey,
                            child: Text(
                              worker.name.substring(0, 1).toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(worker.name),
                          subtitle: Text(worker.email),
                          trailing: IconButton(
                            onPressed: () => _assignWorker(worker),
                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.green,
                            ),
                            tooltip: 'Assign to branch',
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _assignWorker(User worker) async {
    try {
      final updatedWorker = worker.copyWith(shopId: widget.shop.id);
      await ref.read(usersProvider.notifier).updateUser(updatedWorker);

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          '${worker.name} assigned to ${widget.shop.name}',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to assign worker: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _unassignWorker(User worker) async {
    try {
      final updatedWorker = worker.copyWith(shopId: null);
      await ref.read(usersProvider.notifier).updateUser(updatedWorker);

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          '${worker.name} removed from ${widget.shop.name}',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to unassign worker: ${e.toString()}',
        );
      }
    }
  }
}

class EditBranchDialog extends ConsumerStatefulWidget {
  final Shop shop;

  const EditBranchDialog({super.key, required this.shop});

  @override
  ConsumerState<EditBranchDialog> createState() => _EditBranchDialogState();
}

class _EditBranchDialogState extends ConsumerState<EditBranchDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.shop.name);
    _locationController = TextEditingController(text: widget.shop.location);
    _addressController = TextEditingController(text: widget.shop.address);
    _phoneController = TextEditingController(
      text: widget.shop.phoneNumber ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Branch'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Branch Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a branch name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveChanges,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedShop = Shop(
        id: widget.shop.id,
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        address: _addressController.text.trim(),
        createdAt: widget.shop.createdAt,
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        managerId: widget.shop.managerId,
        isActive: widget.shop.isActive,
      );

      await ref.read(shopsProvider.notifier).updateShop(updatedShop);

      if (mounted) {
        Navigator.pop(context);
        ErrorHandler.showSuccessSnackBar(
          context,
          'Branch updated successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to update branch: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

class PerformanceReportSheet extends StatelessWidget {
  final List<Shop> shops;
  final List<Sale> sales;

  const PerformanceReportSheet({
    super.key,
    required this.shops,
    required this.sales,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Text(
                'Performance Report',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Performance List
          Expanded(
            child: ListView.builder(
              itemCount: shops.length,
              itemBuilder: (context, index) {
                final shop = shops[index];
                final shopSales = sales
                    .where((s) => s.shopId == shop.id)
                    .toList();
                final revenue = shopSales.fold<double>(
                  0,
                  (sum, sale) => sum + sale.totalPrice,
                );
                final todaySales = shopSales
                    .where(
                      (s) =>
                          s.saleDate.day == DateTime.now().day &&
                          s.saleDate.month == DateTime.now().month &&
                          s.saleDate.year == DateTime.now().year,
                    )
                    .length;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        (index + 1).toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(shop.name),
                    subtitle: Text('Today: $todaySales sales'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'TZS ${revenue.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          '${shopSales.length} total sales',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
