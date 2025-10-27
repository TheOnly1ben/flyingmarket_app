import 'dart:convert';
import 'dart:developer' as developer;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineService {
  static const String _queueKey = 'offline_queue';
  static const String _lastSyncKey = 'last_sync';
  static const String _cachedDataKey = 'cached_data';

  final SharedPreferences _prefs;
  final Connectivity _connectivity = Connectivity();

  OfflineService(this._prefs);

  // Offline queue for pending operations
  Future<void> addToQueue(OfflineOperation operation) async {
    try {
      final queue = await getQueue();
      queue.add(operation);

      final jsonQueue = queue.map((op) => op.toJson()).toList();
      await _prefs.setString(_queueKey, jsonEncode(jsonQueue));

      developer.log('Added operation to offline queue: ${operation.type}');
    } catch (e) {
      developer.log('Error adding to offline queue: $e');
    }
  }

  Future<List<OfflineOperation>> getQueue() async {
    try {
      final queueJson = _prefs.getString(_queueKey);
      if (queueJson == null) return [];

      final List<dynamic> queueList = jsonDecode(queueJson);
      return queueList.map((json) => OfflineOperation.fromJson(json)).toList();
    } catch (e) {
      developer.log('Error getting offline queue: $e');
      return [];
    }
  }

  Future<void> clearQueue() async {
    await _prefs.remove(_queueKey);
  }

  // Connectivity checking
  Future<bool> isOnline() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (e) {
      developer.log('Error checking connectivity: $e');
      return false;
    }
  }

  Stream<bool> get connectivityStream {
    return _connectivity.onConnectivityChanged.map(
      (result) => result != ConnectivityResult.none,
    );
  }

  // Data caching
  Future<void> cacheData(String key, dynamic data) async {
    try {
      final cachedData = await _getCachedData();
      cachedData[key] = data;

      await _prefs.setString(_cachedDataKey, jsonEncode(cachedData));
      developer.log('Cached data for key: $key');
    } catch (e) {
      developer.log('Error caching data: $e');
    }
  }

  Future<T?> getCachedData<T>(String key) async {
    try {
      final cachedData = await _getCachedData();
      return cachedData[key] as T?;
    } catch (e) {
      developer.log('Error getting cached data: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> _getCachedData() async {
    try {
      final cachedJson = _prefs.getString(_cachedDataKey);
      if (cachedJson == null) return {};

      return Map<String, dynamic>.from(jsonDecode(cachedJson));
    } catch (e) {
      developer.log('Error getting cached data: $e');
      return {};
    }
  }

  // Sync operations
  Future<void> setLastSyncTime(DateTime time) async {
    await _prefs.setString(_lastSyncKey, time.toIso8601String());
  }

  Future<DateTime?> getLastSyncTime() async {
    final timeString = _prefs.getString(_lastSyncKey);
    if (timeString == null) return null;

    try {
      return DateTime.parse(timeString);
    } catch (e) {
      developer.log('Error parsing last sync time: $e');
      return null;
    }
  }

  // Conflict resolution helpers
  bool isNewerThan(DateTime? localTime, DateTime? remoteTime) {
    if (localTime == null) return false;
    if (remoteTime == null) return true;
    return localTime.isAfter(remoteTime);
  }

  // Generate unique offline IDs
  String generateOfflineId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;
    return 'offline_${timestamp}_$random';
  }

  // Check if ID is offline-generated
  bool isOfflineId(String id) {
    return id.startsWith('offline_');
  }
}

class OfflineOperation {
  final String id;
  final String type; // 'create', 'update', 'delete'
  final String entityType; // 'product', 'sale', 'shop'
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final int priority; // Higher number = higher priority

  OfflineOperation({
    required this.id,
    required this.type,
    required this.entityType,
    required this.data,
    required this.timestamp,
    this.priority = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'entityType': entityType,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'priority': priority,
    };
  }

  factory OfflineOperation.fromJson(Map<String, dynamic> json) {
    return OfflineOperation(
      id: json['id'],
      type: json['type'],
      entityType: json['entityType'],
      data: Map<String, dynamic>.from(json['data']),
      timestamp: DateTime.parse(json['timestamp']),
      priority: json['priority'] ?? 0,
    );
  }
}

class SyncService {
  final OfflineService _offlineService;

  SyncService(this._offlineService);

  // Sync pending operations to server
  Future<SyncResult> syncToServer() async {
    try {
      if (!await _offlineService.isOnline()) {
        return SyncResult(success: false, message: 'No internet connection');
      }

      final queue = await _offlineService.getQueue();
      if (queue.isEmpty) {
        return SyncResult(success: true, message: 'No pending operations');
      }

      // Sort by priority (high to low), then by timestamp (old to new)
      queue.sort((a, b) {
        if (a.priority != b.priority) {
          return b.priority.compareTo(a.priority);
        }
        return a.timestamp.compareTo(b.timestamp);
      });

      int syncedCount = 0;
      final List<String> errors = [];

      for (final operation in queue) {
        try {
          await _processSyncOperation(operation);
          syncedCount++;
          developer.log(
            'Synced operation: ${operation.type} ${operation.entityType}',
          );
        } catch (e) {
          errors.add(
            'Failed to sync ${operation.type} ${operation.entityType}: $e',
          );
          developer.log('Sync error: $e');
        }
      }

      if (errors.isEmpty) {
        await _offlineService.clearQueue();
        await _offlineService.setLastSyncTime(DateTime.now());
        return SyncResult(
          success: true,
          message: 'Synced $syncedCount operations successfully',
        );
      } else {
        return SyncResult(
          success: false,
          message: 'Synced $syncedCount operations, ${errors.length} failed',
          errors: errors,
        );
      }
    } catch (e) {
      developer.log('Sync to server error: $e');
      return SyncResult(success: false, message: 'Sync failed: $e');
    }
  }

  Future<void> _processSyncOperation(OfflineOperation operation) async {
    // This would integrate with your actual backend service
    // For now, we'll simulate the sync process

    developer.log(
      'Processing sync operation: ${operation.type} ${operation.entityType}',
    );

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    switch (operation.entityType) {
      case 'product':
        await _syncProduct(operation);
        break;
      case 'sale':
        await _syncSale(operation);
        break;
      case 'shop':
        await _syncShop(operation);
        break;
      default:
        throw Exception('Unknown entity type: ${operation.entityType}');
    }
  }

  Future<void> _syncProduct(OfflineOperation operation) async {
    // Implement product sync logic
    switch (operation.type) {
      case 'create':
        // Upload new product to server
        break;
      case 'update':
        // Update existing product on server
        break;
      case 'delete':
        // Delete product from server
        break;
    }
  }

  Future<void> _syncSale(OfflineOperation operation) async {
    // Implement sale sync logic
    switch (operation.type) {
      case 'create':
        // Upload new sale to server
        break;
      case 'update':
        // Update existing sale on server
        break;
      case 'delete':
        // Delete sale from server
        break;
    }
  }

  Future<void> _syncShop(OfflineOperation operation) async {
    // Implement shop sync logic
    switch (operation.type) {
      case 'create':
        // Upload new shop to server
        break;
      case 'update':
        // Update existing shop on server
        break;
      case 'delete':
        // Delete shop from server
        break;
    }
  }

  // Download latest data from server
  Future<SyncResult> syncFromServer({DateTime? since}) async {
    try {
      if (!await _offlineService.isOnline()) {
        return SyncResult(success: false, message: 'No internet connection');
      }

      since ??= await _offlineService.getLastSyncTime();

      // Simulate downloading data from server
      await Future.delayed(const Duration(seconds: 1));

      // Cache downloaded data
      await _offlineService.cacheData('products', []);
      await _offlineService.cacheData('sales', []);
      await _offlineService.cacheData('shops', []);

      await _offlineService.setLastSyncTime(DateTime.now());

      return SyncResult(
        success: true,
        message: 'Downloaded latest data from server',
      );
    } catch (e) {
      developer.log('Sync from server error: $e');
      return SyncResult(success: false, message: 'Download failed: $e');
    }
  }

  // Auto-sync when connectivity is restored
  Future<void> startAutoSync() async {
    _offlineService.connectivityStream.listen((isOnline) async {
      if (isOnline) {
        developer.log('Connectivity restored, starting auto-sync');
        await syncToServer();
        await syncFromServer();
      }
    });
  }
}

class SyncResult {
  final bool success;
  final String message;
  final List<String> errors;

  SyncResult({
    required this.success,
    required this.message,
    this.errors = const [],
  });
}

// Conflict resolution strategies
enum ConflictResolution {
  useLocal, // Keep local changes
  useRemote, // Use server version
  merge, // Attempt to merge both
  askUser, // Prompt user to decide
}

class ConflictResolver {
  static Future<T> resolveConflict<T>({
    required T localData,
    required T remoteData,
    required ConflictResolution strategy,
    DateTime? localTimestamp,
    DateTime? remoteTimestamp,
  }) async {
    switch (strategy) {
      case ConflictResolution.useLocal:
        return localData;

      case ConflictResolution.useRemote:
        return remoteData;

      case ConflictResolution.merge:
        // This would implement smart merging logic based on data type
        // For now, we'll use the newer timestamp
        if (localTimestamp != null && remoteTimestamp != null) {
          return localTimestamp.isAfter(remoteTimestamp)
              ? localData
              : remoteData;
        }
        return localData;

      case ConflictResolution.askUser:
        // This would show a UI dialog for user to choose
        // For now, default to local
        return localData;
    }
  }
}
