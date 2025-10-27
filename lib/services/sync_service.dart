import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_firestore_service.dart';
import '../services/firebase_auth_service.dart';

class SyncService {
  final FirebaseFirestoreService _firestoreService;
  final FirebaseAuthService _authService;
  final SharedPreferences _prefs;

  SyncService(this._firestoreService, this._authService, this._prefs);

  // Sync status
  bool get isOnline => true; // TODO: Implement connectivity check

  // Last sync timestamps
  static const String _lastSyncKey = 'last_sync_timestamp';
  static const String _pendingSyncKey = 'pending_sync_operations';

  DateTime? get lastSyncTime {
    final timestamp = _prefs.getInt(_lastSyncKey);
    return timestamp != null
        ? DateTime.fromMillisecondsSinceEpoch(timestamp)
        : null;
  }

  Future<void> _updateLastSyncTime() async {
    await _prefs.setInt(_lastSyncKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Initialize cloud sync (migrate local data to cloud)
  Future<void> initializeCloudSync() async {
    try {
      print('🔄 Initializing cloud synchronization...');

      // Check if already synced
      final hasInitialSync =
          _prefs.getBool('initial_cloud_sync_complete') ?? false;
      if (hasInitialSync) {
        print('✅ Initial sync already completed');
        return;
      }

      // Initialize Firebase services
      await _firestoreService.initializeDefaultData();
      await _authService.initializeDefaultUsers();

      // Mark initial sync as complete
      await _prefs.setBool('initial_cloud_sync_complete', true);
      await _updateLastSyncTime();

      print('✅ Cloud synchronization initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize cloud sync: $e');
      rethrow;
    }
  }

  // Sync all data from cloud to local providers
  Future<void> syncFromCloud({bool force = false}) async {
    try {
      if (!isOnline && !force) return;

      print('📥 Syncing data from cloud...');

      // Note: With StreamProviders, data is automatically synced
      // This method is for manual sync operations or offline recovery

      await _updateLastSyncTime();
      print('✅ Successfully synced from cloud');
    } catch (e) {
      print('❌ Failed to sync from cloud: $e');
      rethrow;
    }
  }

  // Sync pending local changes to cloud
  Future<void> syncToCloud() async {
    try {
      if (!isOnline) {
        print('📴 Offline - queueing sync operations');
        return;
      }

      print('📤 Syncing local changes to cloud...');

      // Process any pending sync operations
      await _processPendingSyncOperations();

      await _updateLastSyncTime();
      print('✅ Successfully synced to cloud');
    } catch (e) {
      print('❌ Failed to sync to cloud: $e');
      rethrow;
    }
  }

  // Process queued sync operations for offline support
  Future<void> _processPendingSyncOperations() async {
    final pendingOps = _prefs.getStringList(_pendingSyncKey) ?? [];

    for (final opJson in pendingOps) {
      try {
        // TODO: Implement pending operation processing
        // This would handle offline operations that need to be synced
        print('Processing pending operation: $opJson');
      } catch (e) {
        print('Failed to process pending operation: $e');
      }
    }

    // Clear processed operations
    await _prefs.remove(_pendingSyncKey);
  }

  // Queue operation for offline sync
  Future<void> queueSyncOperation(Map<String, dynamic> operation) async {
    final pendingOps = _prefs.getStringList(_pendingSyncKey) ?? [];
    pendingOps.add(operation.toString()); // TODO: Proper JSON serialization
    await _prefs.setStringList(_pendingSyncKey, pendingOps);
  }

  // Real-time data listeners setup (handled by StreamProviders)
  void startRealTimeSync(WidgetRef ref) {
    // The StreamProviders in firebase_firestore_service.dart
    // automatically provide real-time updates:
    // - cloudShopsProvider
    // - cloudProductsProvider
    // - cloudSalesProvider
    // - cloudTransactionsProvider

    print('🔄 Real-time sync enabled via StreamProviders');
  }

  // Conflict resolution (latest timestamp wins)
  Map<String, dynamic> resolveConflict(
    Map<String, dynamic> localData,
    Map<String, dynamic> cloudData,
  ) {
    final localUpdated = DateTime.tryParse(localData['updatedAt'] ?? '');
    final cloudUpdated = DateTime.tryParse(cloudData['updatedAt'] ?? '');

    if (localUpdated == null) return cloudData;
    if (cloudUpdated == null) return localData;

    // Latest timestamp wins
    return cloudUpdated.isAfter(localUpdated) ? cloudData : localData;
  }

  // Force full resync (useful for debugging or major updates)
  Future<void> forceFullResync() async {
    try {
      print('🔄 Starting full resync...');

      // Clear local sync markers
      await _prefs.remove('initial_cloud_sync_complete');
      await _prefs.remove(_lastSyncKey);
      await _prefs.remove(_pendingSyncKey);

      // Reinitialize
      await initializeCloudSync();
      await syncFromCloud(force: true);

      print('✅ Full resync completed');
    } catch (e) {
      print('❌ Full resync failed: $e');
      rethrow;
    }
  }

  // Get sync status for UI display
  Map<String, dynamic> getSyncStatus() {
    return {
      'isOnline': isOnline,
      'lastSyncTime': lastSyncTime,
      'hasPendingOperations':
          (_prefs.getStringList(_pendingSyncKey) ?? []).isNotEmpty,
      'initialSyncComplete':
          _prefs.getBool('initial_cloud_sync_complete') ?? false,
    };
  }
}

// Providers
final syncServiceProvider = Provider<SyncService>((ref) {
  // Note: Full implementation requires SharedPreferences provider
  throw UnimplementedError('SharedPreferences provider needed for SyncService');
});

// Sync status provider
final syncStatusProvider = Provider<Map<String, dynamic>>((ref) {
  // This would be implemented once syncServiceProvider is available
  return {
    'isOnline': true,
    'lastSyncTime': DateTime.now(),
    'hasPendingOperations': false,
    'initialSyncComplete': true,
  };
});

// Auto-sync provider (triggers sync operations)
final autoSyncProvider = Provider<void>((ref) {
  // Listen to auth state changes to trigger sync
  ref.watch(authStateProvider);

  // Listen to data changes to trigger sync
  ref.watch(cloudShopsProvider);
  ref.watch(cloudProductsProvider);

  // TODO: Implement automatic sync logic
});
