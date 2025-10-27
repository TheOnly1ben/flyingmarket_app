import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business_models.dart';
import '../services/cloud_notification_service.dart';
import '../services/theme_service.dart';

final notificationPreferencesProvider = FutureProvider<NotificationPreferences>(
  (ref) async {
    final service = CloudNotificationService();
    return await service.getNotificationPreferences();
  },
);

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final preferencesAsync = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🔔 Notification Settings'),
        backgroundColor: context.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: preferencesAsync.when(
        data: (preferences) => _buildSettingsList(preferences),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorView(error),
      ),
    );
  }

  Widget _buildSettingsList(NotificationPreferences preferences) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active,
                      color: context.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Notification Preferences',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Customize which notifications you want to receive. Changes are saved automatically.',
                  style: TextStyle(color: context.subtitleColor, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Business notifications
        _buildSectionCard('Business Notifications', Icons.business, [
          _buildSwitchTile(
            'Low Stock Alerts',
            'Get notified when inventory is running low',
            Icons.inventory_2,
            preferences.lowStockAlerts,
            (value) =>
                _updatePreference(preferences.copyWith(lowStockAlerts: value)),
          ),
          _buildSwitchTile(
            'Sales Summaries',
            'Daily and weekly sales performance reports',
            Icons.analytics,
            preferences.salesSummaries,
            (value) =>
                _updatePreference(preferences.copyWith(salesSummaries: value)),
          ),
        ]),
        const SizedBox(height: 16),

        // Customer notifications
        _buildSectionCard('Customer Communications', Icons.people, [
          _buildSwitchTile(
            'Customer Notifications',
            'Purchase confirmations and loyalty updates',
            Icons.receipt,
            preferences.customerNotifications,
            (value) => _updatePreference(
              preferences.copyWith(customerNotifications: value),
            ),
          ),
        ]),
        const SizedBox(height: 16),

        // Marketing notifications
        _buildSectionCard('Marketing & Promotions', Icons.campaign, [
          _buildSwitchTile(
            'Marketing Notifications',
            'Promotional offers and product updates',
            Icons.local_offer,
            preferences.marketingNotifications,
            (value) => _updatePreference(
              preferences.copyWith(marketingNotifications: value),
            ),
          ),
        ]),
        const SizedBox(height: 16),

        // Test notification button
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Test Notifications',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Send a test notification to verify your settings.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _sendTestNotification,
                    icon: const Icon(Icons.send),
                    label: const Text('Send Test Notification'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: context.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: context.subtitleColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: _isLoading ? null : onChanged,
        activeColor: context.primaryColor,
      ),
    );
  }

  Widget _buildErrorView(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
            const SizedBox(height: 16),
            const Text(
              'Failed to load notification settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(color: context.subtitleColor, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(notificationPreferencesProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updatePreference(NotificationPreferences preferences) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final service = CloudNotificationService();
      await service.updateNotificationPreferences(preferences);

      // Refresh the provider
      ref.invalidate(notificationPreferencesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification preferences updated'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update preferences: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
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

  void _sendTestNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.notifications, color: Colors.white),
            SizedBox(width: 8),
            Text('Test notification sent! 📱'),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 3),
      ),
    );
  }
}
