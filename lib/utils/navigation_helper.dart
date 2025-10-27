import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Enhanced navigation helper for dynamic forward and backward navigation
class AppNavigation {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Navigation history stack
  static final List<String> _navigationHistory = [];

  // Add route to history
  static void _addToHistory(String route) {
    // Don't add duplicate consecutive routes
    if (_navigationHistory.isEmpty || _navigationHistory.last != route) {
      _navigationHistory.add(route);
    }

    // Keep history to reasonable size
    if (_navigationHistory.length > 20) {
      _navigationHistory.removeAt(0);
    }
  }

  // Enhanced navigation methods
  static void go(BuildContext context, String route) {
    _addToHistory(route);
    context.go(route);
  }

  static void push(BuildContext context, String route) {
    _addToHistory(route);
    context.push(route);
  }

  static void replace(BuildContext context, String route) {
    _addToHistory(route);
    context.pushReplacement(route);
  }

  // Smart back navigation
  static void back(BuildContext context) {
    if (_navigationHistory.length > 1) {
      // Remove current route
      _navigationHistory.removeLast();

      // Go to previous route
      final previousRoute = _navigationHistory.last;
      context.go(previousRoute);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      // Fallback to home/dashboard
      context.go('/cloud-dashboard');
    }
  }

  // Get navigation history
  static List<String> get history => List.unmodifiable(_navigationHistory);

  // Clear history
  static void clearHistory() {
    _navigationHistory.clear();
  }

  // Check if can go back
  static bool canGoBack(BuildContext context) {
    return _navigationHistory.length > 1 || Navigator.of(context).canPop();
  }

  // Navigate to dashboard based on user role
  static void toDashboard(BuildContext context, {String? userRole}) {
    final route = userRole == 'admin' ? '/admin' : '/cloud-dashboard';
    go(context, route);
  }

  // Quick navigation methods for common routes
  static void toReports(BuildContext context) => go(context, '/reports');
  static void toTransactions(BuildContext context) =>
      go(context, '/transactions');
  static void toProducts(BuildContext context) => go(context, '/products');
  static void toShops(BuildContext context) => go(context, '/shops');
  static void toUsers(BuildContext context) => go(context, '/users');
  static void toSettings(BuildContext context) => go(context, '/settings');
  static void toLogin(BuildContext context) => go(context, '/login');

  // Breadcrumb navigation
  static List<NavigationBreadcrumb> getBreadcrumbs() {
    return _navigationHistory.map((route) {
      return NavigationBreadcrumb(title: _getRouteTitle(route), route: route);
    }).toList();
  }

  // Get user-friendly title for route
  static String _getRouteTitle(String route) {
    switch (route) {
      case '/cloud-dashboard':
        return 'Dashboard';
      case '/admin':
        return 'Admin';
      case '/worker':
        return 'Worker';
      case '/reports':
        return 'Reports';
      case '/transactions':
        return 'Transactions';
      case '/products':
        return 'Products';
      case '/shops':
        return 'Shops';
      case '/users':
        return 'Users';
      case '/settings':
        return 'Settings';
      case '/login':
        return 'Login';
      default:
        return route.replaceAll('/', '').replaceAll('-', ' ').toUpperCase();
    }
  }
}

/// Navigation breadcrumb model
class NavigationBreadcrumb {
  final String title;
  final String route;

  const NavigationBreadcrumb({required this.title, required this.route});
}

/// Enhanced AppBar with smart back button
class SmartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showBreadcrumbs;

  const SmartAppBar({
    super.key,
    required this.title,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.showBackButton = true,
    this.onBackPressed,
    this.showBreadcrumbs = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: showBreadcrumbs ? _buildBreadcrumbs(context) : Text(title),
      backgroundColor: backgroundColor ?? const Color(0xFF1976D2),
      foregroundColor: foregroundColor ?? Colors.white,
      elevation: 4,
      leading: showBackButton && AppNavigation.canGoBack(context)
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBackPressed ?? () => AppNavigation.back(context),
            )
          : null,
      actions: actions,
    );
  }

  Widget _buildBreadcrumbs(BuildContext context) {
    final breadcrumbs = AppNavigation.getBreadcrumbs();

    if (breadcrumbs.length <= 1) {
      return Text(title);
    }

    return Row(
      children: [
        for (int i = 0; i < breadcrumbs.length; i++) ...[
          if (i > 0) const Icon(Icons.chevron_right, size: 16),
          GestureDetector(
            onTap: () => AppNavigation.go(context, breadcrumbs[i].route),
            child: Text(
              breadcrumbs[i].title,
              style: TextStyle(
                fontSize: i == breadcrumbs.length - 1 ? 18 : 14,
                fontWeight: i == breadcrumbs.length - 1
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: i == breadcrumbs.length - 1
                    ? Colors.white
                    : Colors.white70,
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Navigation drawer with smart highlighting
class SmartNavigationDrawer extends StatelessWidget {
  final String currentRoute;
  final String? userRole;

  const SmartNavigationDrawer({
    super.key,
    required this.currentRoute,
    this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.flight_takeoff, color: Colors.white, size: 48),
                SizedBox(height: 8),
                Text(
                  'FlyingMarket',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Cloud Business Platform',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Navigation items
          _buildNavItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            route: '/cloud-dashboard',
          ),

          if (userRole == 'admin') ...[
            _buildNavItem(
              context,
              icon: Icons.store,
              title: 'Manage Shops',
              route: '/shops',
            ),
            _buildNavItem(
              context,
              icon: Icons.people,
              title: 'User Management',
              route: '/users',
            ),
          ],

          _buildNavItem(
            context,
            icon: Icons.inventory,
            title: 'Products',
            route: '/products',
          ),
          _buildNavItem(
            context,
            icon: Icons.analytics,
            title: 'Reports & Analytics',
            route: '/reports',
          ),
          _buildNavItem(
            context,
            icon: Icons.history,
            title: 'Transaction History',
            route: '/transactions',
          ),
          _buildNavItem(
            context,
            icon: Icons.settings,
            title: 'Settings',
            route: '/settings',
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign Out'),
            onTap: () {
              // TODO: Implement sign out
              Navigator.of(context).pop();
              AppNavigation.go(context, '/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final isSelected = currentRoute == route;

    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFF1976D2) : null),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? const Color(0xFF1976D2) : null,
        ),
      ),
      selected: isSelected,
      onTap: () {
        Navigator.of(context).pop(); // Close drawer
        AppNavigation.go(context, route);
      },
    );
  }
}

/// Bottom navigation bar with smart highlighting
class SmartBottomNavigationBar extends StatelessWidget {
  final String currentRoute;
  final String? userRole;

  const SmartBottomNavigationBar({
    super.key,
    required this.currentRoute,
    this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(
        icon: Icons.dashboard,
        label: 'Dashboard',
        route: '/cloud-dashboard',
      ),
      _NavItem(icon: Icons.analytics, label: 'Reports', route: '/reports'),
      _NavItem(icon: Icons.history, label: 'History', route: '/transactions'),
      if (userRole == 'admin')
        _NavItem(icon: Icons.settings, label: 'Settings', route: '/settings'),
    ];

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _getCurrentIndex(items),
      selectedItemColor: const Color(0xFF1976D2),
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index < items.length) {
          AppNavigation.go(context, items[index].route);
        }
      },
      items: items
          .map(
            (item) => BottomNavigationBarItem(
              icon: Icon(item.icon),
              label: item.label,
            ),
          )
          .toList(),
    );
  }

  int _getCurrentIndex(List<_NavItem> items) {
    for (int i = 0; i < items.length; i++) {
      if (items[i].route == currentRoute) {
        return i;
      }
    }
    return 0;
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}
