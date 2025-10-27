import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_providers.dart';

class WorkerDashboard extends ConsumerWidget {
  const WorkerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final shopData = ref.watch(shopsProvider);

    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('No user logged in')));
    }

    // Handle case where shops are not loaded yet
    if (shopData.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Find user's shop or use first available shop as fallback
    final userShop =
        shopData.where((shop) => shop.id == currentUser.shopId).isNotEmpty
        ? shopData.firstWhere((shop) => shop.id == currentUser.shopId)
        : shopData.first;

    return Scaffold(
      appBar: AppBar(
        title: Text('${userShop.name} Dashboard'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(currentUserProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF1976D2),
                      child: Text(
                        currentUser.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${currentUser.name}!',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${userShop.name} - ${userShop.location}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Shop Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shop Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Shop Name', userShop.name),
                    _buildInfoRow('Location', userShop.location),
                    _buildInfoRow('ID', userShop.id),
                    _buildInfoRow(
                      'Status',
                      userShop.isActive ? 'Active' : 'Inactive',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildActionCard(
                  'Record Sale',
                  Icons.point_of_sale,
                  Colors.green,
                  () => context.go('/sales-record'),
                ),
                _buildActionCard(
                  'View Stock',
                  Icons.inventory_2,
                  Colors.blue,
                  () => context.go('/stock-management'),
                ),
                _buildActionCard(
                  'Transaction History',
                  Icons.receipt_long,
                  Colors.orange,
                  () => context.go('/transactions'),
                ),
                _buildActionCard(
                  'Customer Management',
                  Icons.people,
                  Colors.teal,
                  () => context.go('/customers'),
                ),
                _buildActionCard(
                  'Product Catalog',
                  Icons.inventory,
                  Colors.indigo,
                  () => context.go('/product-management'),
                ),
                _buildActionCard(
                  'Reports',
                  Icons.assessment,
                  Colors.purple,
                  () => context.go('/reports'),
                ),
                _buildActionCard(
                  'Settings',
                  Icons.settings,
                  Colors.grey,
                  () => context.go('/settings'),
                ),
                _buildActionCard(
                  'Analytics',
                  Icons.analytics,
                  Colors.red,
                  () => context.go('/analytics'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Today's Summary (placeholder)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Today\'s Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Sales', '0', Icons.attach_money),
                        _buildSummaryItem('Items', '0', Icons.shopping_cart),
                        _buildSummaryItem('Customers', '0', Icons.people),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/sales-record'),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Quick Sale'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.grey),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
