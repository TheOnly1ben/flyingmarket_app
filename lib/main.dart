import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'screens/admin_dashboard.dart';
import 'screens/worker_dashboard.dart';
import 'screens/reports_screen.dart';
import 'screens/transaction_history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/admin/cloud_dashboard_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/customer_management_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/notification_settings_screen.dart';
import 'screens/sales_recording_screen.dart';
import 'screens/stock_management_screen.dart';
import 'screens/product_management_screen.dart';
import 'screens/branch_management_screen.dart';
import 'screens/user_management_screen.dart';
import 'services/cloud_notification_service.dart';
import 'services/theme_service.dart';
import 'providers/app_providers.dart';

// Firebase background messaging handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await firebaseMessagingBackgroundHandler(message);
  } catch (e) {
    print('⚠️ Background messaging handler failed: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Platform-aware Firebase initialization
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Platform-specific setup
    if (!kIsWeb) {
      // Mobile platforms (Android/iOS) - Set up background message handler
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );
      print('📱 Mobile Firebase services initialized');
    } else {
      // Web platform - Firebase messaging works differently on web
      print('🌐 Web Firebase services initialized');
    }

    print('🔥 Firebase initialized successfully');
    print('🚀 Starting FlyingMarket in Production Mode');
    print('☁️ Using Firebase Authentication & Firestore');
    print('📊 Project: flyingmarket-business-app');
  } catch (e) {
    print('❌ Firebase initialization failed: $e');
    print('📱 Falling back to development mode');
  }

  runApp(const ProviderScope(child: FlyingMarketApp()));
}

class FlyingMarketApp extends ConsumerWidget {
  const FlyingMarketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = _createRouter(ref);
    final themeMode = ref.watch(themeServiceProvider);

    return MaterialApp.router(
      title: 'FlyingMarket',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }

  GoRouter _createRouter(WidgetRef ref) {
    return GoRouter(
      initialLocation: '/splash',
      redirect: (context, state) {
        final currentUser = ref.read(currentUserProvider);
        final isLoggedIn = currentUser != null;

        // Allow splash screen always
        if (state.matchedLocation == '/splash') {
          return null;
        }

        // If not logged in and not on login page, redirect to login
        if (!isLoggedIn && !state.matchedLocation.startsWith('/login')) {
          return '/login';
        }

        // If logged in and on login page, redirect to appropriate dashboard
        if (isLoggedIn && state.matchedLocation.startsWith('/login')) {
          return '/cloud-dashboard'; // Default to cloud dashboard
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
          builder: (context, state) => const LoginScreen(),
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
        GoRoute(
          path: '/analytics',
          builder: (context, state) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: '/customers',
          builder: (context, state) => const CustomerManagementScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/notification-settings',
          builder: (context, state) => const NotificationSettingsScreen(),
        ),
        GoRoute(
          path: '/sales-record',
          builder: (context, state) => const SalesRecordingScreen(),
        ),
        GoRoute(
          path: '/stock-management',
          builder: (context, state) => const StockManagementScreen(),
        ),
        GoRoute(
          path: '/product-management',
          builder: (context, state) => const ProductManagementScreen(),
        ),
        GoRoute(
          path: '/branch-management',
          builder: (context, state) => const BranchManagementScreen(),
        ),
        GoRoute(
          path: '/user-management',
          builder: (context, state) => const UserManagementScreen(),
        ),
      ],
    );
  }
}

/// Splash screen to initialize data and check authentication
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _progressController;

  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _textOpacity;
  late Animation<double> _progressValue;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initialize();
  }

  void _setupAnimations() {
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoRotation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeIn));

    _progressValue = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Start animations
    _logoController.forward().then((_) {
      _textController.forward();
      _progressController.forward();
    });
  }

  Future<void> _initialize() async {
    try {
      // Wait for animations to complete
      await Future.delayed(const Duration(seconds: 3));

      if (mounted) {
        // For development without Firebase project, go directly to cloud dashboard
        context.go('/cloud-dashboard');
      }
    } catch (e) {
      print('Initialization error: $e');
      if (mounted) {
        context.go('/cloud-dashboard'); // Fallback to cloud dashboard
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1976D2), Color(0xFF1565C0), Color(0xFF0D47A1)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // Animated Logo
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _logoScale.value,
                      child: Transform.rotate(
                        angle: _logoRotation.value * 0.1,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(60),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.flight_takeoff,
                            size: 60,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Animated Text
                AnimatedBuilder(
                  animation: _textController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _textOpacity.value,
                      child: Column(
                        children: [
                          Text(
                            'FlyingMarket',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.3),
                                  offset: const Offset(2, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Cloud Business Platform',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const Spacer(flex: 2),

                // Loading Progress
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          return Container(
                            width: double.infinity,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _progressValue.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.5),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          final progress = (_progressValue.value * 100).round();
                          return Text(
                            'Initializing Cloud Services... $progress%',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w300,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
