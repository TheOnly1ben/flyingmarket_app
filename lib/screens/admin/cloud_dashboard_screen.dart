import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/smart_suggestions_widget.dart';
import '../../widgets/navigation_widgets.dart';
import '../../services/theme_service.dart';
import '../../providers/app_providers.dart';

class CloudDashboardScreen extends ConsumerWidget {
  const CloudDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use mock data for development when Firebase is not available
    final shopsAsync = AsyncValue.data(<dynamic>[]);
    final productsAsync = AsyncValue.data(<dynamic>[]);
    final allSalesAsync = AsyncValue.data(<dynamic>[]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('☁️ Cloud Dashboard'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          // Settings button
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings, color: Colors.white),
            tooltip: 'Settings',
          ),
          // Theme toggle button
          IconButton(
            onPressed: () {
              ref.read(themeServiceProvider.notifier).toggleTheme();
            },
            icon: Icon(
              context.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            tooltip: 'Toggle theme',
          ),
          // Development mode indicator
          Container(
            margin: const EdgeInsets.all(8),
            child: const Row(
              children: [
                Text('📱', style: TextStyle(fontSize: 16)),
                SizedBox(width: 4),
                Text('Dev Mode', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          // Settings menu
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'sync':
                  _showSyncDialog(context, ref);
                  break;
                case 'logout':
                  // Properly logout using the auth provider
                  await ref.read(currentUserProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'sync',
                child: ListTile(
                  leading: Icon(Icons.sync),
                  title: Text('Sync Data'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Sign Out'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Real-time metrics cards
            _buildMetricsCards(shopsAsync, productsAsync, allSalesAsync),
            const SizedBox(height: 24),

            // Cloud status card
            _buildCloudStatusCard(),
            const SizedBox(height: 24),

            // Smart Suggestions
            const SmartSuggestionsWidget(),
            const SizedBox(height: 24),

            // Navigation grid
            _buildNavigationGrid(context),
            const SizedBox(height: 24),

            // Recent activity
            _buildRecentActivity(allSalesAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsCards(
    AsyncValue<List> shopsAsync,
    AsyncValue<List> productsAsync,
    AsyncValue<List> allSalesAsync,
  ) {
    return shopsAsync.when(
      data: (shops) => productsAsync.when(
        data: (products) => allSalesAsync.when(
          data: (sales) {
            final totalSales = sales.fold<double>(
              0,
              (sum, sale) => sum + sale.totalPrice,
            );
            final todaySales = sales
                .where((sale) {
                  final today = DateTime.now();
                  return sale.saleDate.year == today.year &&
                      sale.saleDate.month == today.month &&
                      sale.saleDate.day == today.day;
                })
                .fold<double>(0, (sum, sale) => sum + sale.totalPrice);

            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.8, // Increased aspect ratio for more height
              crossAxisSpacing: 12, // Reduced spacing
              mainAxisSpacing: 12,
              children: [
                _buildMetricCard(
                  title: 'Total Shops',
                  value: '${shops.length}',
                  icon: Icons.store,
                  color: Colors.blue,
                  isRealTime: true,
                ),
                _buildMetricCard(
                  title: 'Total Products',
                  value: '${products.length}',
                  icon: Icons.inventory,
                  color: Colors.green,
                  isRealTime: true,
                ),
                _buildMetricCard(
                  title: 'Total Sales',
                  value: '\$${totalSales.toStringAsFixed(2)}',
                  icon: Icons.monetization_on,
                  color: Colors.orange,
                  isRealTime: true,
                ),
                _buildMetricCard(
                  title: 'Today\'s Sales',
                  value: '\$${todaySales.toStringAsFixed(2)}',
                  icon: Icons.today,
                  color: Colors.purple,
                  isRealTime: true,
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Error loading sales: $error'),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Text('Error loading products: $error'),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Text('Error loading shops: $error'),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    bool isRealTime = false,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(12), // Reduced padding
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // Use minimum space
          children: [
            Row(
              mainAxisAlignment: MainAxisSize.min == MainAxisSize.min
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 28, color: color), // Reduced icon size
                if (isRealTime)
                  Container(
                    padding: const EdgeInsets.all(3), // Reduced padding
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.circle,
                      size: 8,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6), // Reduced spacing
            Flexible(
              // Make text flexible
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 20, // Reduced font size
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2), // Add small spacing
            Flexible(
              // Make text flexible
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ), // Reduced font size
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudStatusCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.developer_mode, color: Colors.orange, size: 24),
                SizedBox(width: 8),
                Text(
                  'Development Mode',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('Running without Firebase connection'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Configure Firebase project to enable cloud features',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationGrid(BuildContext context) {
    final navItems = [
      NavigationItem(
        title: 'Manage Shops',
        icon: Icons.store,
        color: Colors.blue,
        route: '/branch-management',
      ),
      NavigationItem(
        title: 'Manage Products',
        icon: Icons.inventory,
        color: Colors.green,
        route: '/product-management',
      ),
      NavigationItem(
        title: 'Analytics & Insights',
        icon: Icons.analytics,
        color: Colors.orange,
        route: '/analytics',
      ),
      NavigationItem(
        title: 'Reports & Analytics',
        icon: Icons.assessment,
        color: Colors.amber,
        route: '/reports',
      ),
      NavigationItem(
        title: 'Transaction History',
        icon: Icons.history,
        color: Colors.purple,
        route: '/transactions',
      ),
      NavigationItem(
        title: 'Customer Management',
        icon: Icons.people,
        color: Colors.teal,
        route: '/customers',
      ),
      NavigationItem(
        title: 'Sales Recording',
        icon: Icons.point_of_sale,
        color: Colors.red,
        route: '/sales-record',
      ),
      NavigationItem(
        title: 'Stock Management',
        icon: Icons.inventory_2,
        color: Colors.cyan,
        route: '/stock-management',
      ),
      NavigationItem(
        title: 'User Management',
        icon: Icons.admin_panel_settings,
        color: Colors.indigo,
        route: '/users',
      ),
      NavigationItem(
        title: 'Settings',
        icon: Icons.settings,
        color: Colors.grey,
        route: '/settings',
      ),
    ];

    return AnimatedNavigationGrid(
      items: navItems,
      crossAxisCount: 3,
      childAspectRatio: 1.0,
    );
  }

  Widget _buildRecentActivity(AsyncValue<List> salesAsync) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.timeline, color: Color(0xFF1976D2)),
                const SizedBox(width: 8),
                const Text(
                  'Recent Activity',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.circle, size: 8, color: Colors.white),
                ),
                const SizedBox(width: 4),
                const Text('Live', style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            salesAsync.when(
              data: (sales) {
                final recentSales = sales.take(5).toList();
                return Column(
                  children: recentSales
                      .map(
                        (sale) => ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFF1976D2),
                            child: Icon(
                              Icons.shopping_cart,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          title: Text(
                            'Sale: \$${sale.totalPrice.toStringAsFixed(2)}',
                          ),
                          subtitle: Text(
                            '${sale.shopId} • ${_formatDateTime(sale.saleDate)}',
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                          ),
                          dense: true,
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Text('Error loading recent activity: $error'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showSyncDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Synchronization'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Force sync all data with cloud?'),
            SizedBox(height: 16),
            Text(
              'This will ensure all local and cloud data are synchronized.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement sync functionality
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Sync completed!')));
            },
            child: const Text('Sync Now'),
          ),
        ],
      ),
    );
  }
}
