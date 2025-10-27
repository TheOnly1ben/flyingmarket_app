import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/business_models.dart';

/// Simple authentication service for managing user sessions
class SimpleAuthService {
  static const String _currentUserKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';

  static SimpleAuthService? _instance;
  SimpleAuthService._internal();
  factory SimpleAuthService() => _instance ??= SimpleAuthService._internal();

  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Initialize authentication service and restore session
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;

    if (isLoggedIn) {
      final userJson = prefs.getString(_currentUserKey);
      if (userJson != null) {
        final userData = json.decode(userJson) as Map<String, dynamic>;
        _currentUser = User.fromJson(userData);
      }
    }
  }

  /// Login with email and password (mock authentication)
  Future<User?> login(String email, String password) async {
    // Mock authentication - in real app, this would call an API
    User? user = await _getMockUser(email, password);

    if (user != null) {
      _currentUser = user.copyWith(lastLoginAt: DateTime.now());
      await _saveSession(_currentUser!);
      return _currentUser;
    }
    return null;
  }

  /// Logout current user
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  /// Save user session to local storage
  Future<void> _saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, json.encode(user.toJson()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  /// Mock user authentication - Replace with real authentication
  Future<User?> _getMockUser(String email, String password) async {
    // Mock admin user
    if (email == 'admin@flyingmarket.com' && password == 'admin123') {
      return User(
        id: 'admin_001',
        name: 'FlyingMarket Admin',
        email: email,
        role: UserRole.admin,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      );
    }

    // Mock worker users for each shop
    final shopWorkers = {
      'tarangire@flyingmarket.com': {
        'name': 'John Tarangire',
        'shopId': 'tarangire',
      },
      'serengeti@flyingmarket.com': {
        'name': 'Mary Serengeti',
        'shopId': 'serengeti',
      },
      'kilimanjaro@flyingmarket.com': {
        'name': 'Peter Kilimanjaro',
        'shopId': 'kilimanjaro',
      },
      'dodoma@flyingmarket.com': {'name': 'Grace Dodoma', 'shopId': 'dodoma'},
      'mwenge@flyingmarket.com': {'name': 'James Mwenge', 'shopId': 'mwenge'},
      'congo@flyingmarket.com': {'name': 'Sarah Congo', 'shopId': 'congo'},
    };

    if (password == 'worker123' && shopWorkers.containsKey(email)) {
      final workerData = shopWorkers[email]!;
      return User(
        id: 'worker_${workerData['shopId']}',
        name: workerData['name']!,
        email: email,
        role: UserRole.worker,
        shopId: workerData['shopId'],
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      );
    }

    return null; // Invalid credentials
  }

  /// Get current logged in user
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);

    if (userJson != null) {
      final userData = json.decode(userJson);
      return User.fromJson(userData);
    }

    return null;
  }

  /// Authenticate user with email and password
  Future<User?> authenticate(String email, String password) async {
    final user = await login(email, password);
    if (user != null) {
      // Save to persistent storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, json.encode(user.toJson()));
      await prefs.setBool(_isLoggedInKey, true);
      _currentUser = user;
    }
    return user;
  }
}
