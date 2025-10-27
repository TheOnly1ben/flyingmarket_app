import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'screens/admin_dashboard.dart';
import 'screens/worker_dashboard.dart';
import 'screens/reports_screen.dart';
import 'screens/transaction_history_screen.dart';
import 'screens/auth/firebase_login_screen.dart';
import 'screens/admin/cloud_dashboard_screen.dart';

// Mock Firebase initialization for development
class MockFirebaseApp {
  static bool _initialized = false;

  static Future<void> initializeApp() async {
    if (_initialized) return;

    print('🔥 Mock Firebase initialized (Development Mode)');
    _initialized = true;
    await Future.delayed(const Duration(milliseconds: 500));
  }

  static bool get isInitialized => _initialized;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Try to initialize Firebase, fallback to mock if it fails
    await MockFirebaseApp.initializeApp();
    print('✅ Firebase initialization completed');
  } catch (e) {
    print('⚠️ Firebase initialization failed, using mock mode: $e');
    await MockFirebaseApp.initializeApp();
  }

  runApp(const ProviderScope(child: FlyingMarketApp()));
}

class FlyingMarketApp extends ConsumerWidget {
  const FlyingMarketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = _createRouter(ref);

    return MaterialApp.router(
      title: 'FlyingMarket - Cloud Business Platform',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: const Color(0xFF1976D2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1976D2),
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1976D2),
            foregroundColor: Colors.white,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFFFD700),
          foregroundColor: Colors.black,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
          primary: const Color(0xFF1976D2),
          secondary: const Color(0xFFFFD700),
        ),
      ),
      routerConfig: router,
    );
  }

  GoRouter _createRouter(WidgetRef ref) {
    return GoRouter(
      initialLocation: '/splash',
      redirect: (context, state) {
        // For development, allow direct access to cloud dashboard
        if (state.matchedLocation == '/splash') {
          return null;
        }

        // For now, redirect to cloud dashboard for development
        if (state.matchedLocation == '/login') {
          return null;
        }

        return null; // No redirect needed
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const FirebaseLoginScreen(),
        ),
        // Legacy routes (still supported for backward compatibility)
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminDashboard(),
        ),
        GoRoute(
          path: '/worker',
          builder: (context, state) => const WorkerDashboard(),
        ),
        // New cloud-based routes
        GoRoute(
          path: '/cloud-dashboard',
          builder: (context, state) => const CloudDashboardScreen(),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsScreen(),
        ),
        GoRoute(
          path: '/transactions',
          builder: (context, state) => const TransactionHistoryScreen(),
        ),
      ],
    );
  }
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Wait for mock initialization
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        // For development, go directly to cloud dashboard
        context.go('/cloud-dashboard');
      }
    } catch (e) {
      print('Initialization error: $e');
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1976D2),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // FlyingMarket Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(60),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.flight_takeoff,
                size: 60,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'FlyingMarket',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cloud Business Platform',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 48),
            const Column(
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                SizedBox(height: 16),
                Text(
                  'Initializing Development Mode...',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
