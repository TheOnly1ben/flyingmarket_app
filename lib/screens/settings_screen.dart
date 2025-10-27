import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/theme_service.dart';
import '../providers/app_providers.dart';
import '../utils/error_handler.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final themeService = ref.watch(themeServiceProvider.notifier);
    final currentTheme = ref.watch(themeServiceProvider);
    final isDarkMode = currentTheme == ThemeMode.dark;
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (currentUser != null) {
              context.go(
                currentUser.role.name == 'admin' ? '/admin' : '/worker',
              );
            } else {
              context.go('/login');
            }
          },
        ),
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Saving settings...')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // User Profile Section
                _buildSectionCard(
                  title: 'Profile',
                  icon: Icons.person,
                  children: [
                    ListTile(
                      leading: const CircleAvatar(child: Text('A')),
                      title: const Text('admin@flyingmarket.com'),
                      subtitle: const Text('Role: Administrator'),
                      trailing: const Icon(Icons.edit),
                      onTap: () => _showEditProfileDialog(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Appearance Section
                _buildSectionCard(
                  title: 'Appearance',
                  icon: Icons.palette,
                  children: [
                    SwitchListTile(
                      title: const Text('Dark Mode'),
                      subtitle: const Text('Use dark theme'),
                      value: isDarkMode,
                      onChanged: (value) {
                        themeService.toggleTheme();
                      },
                    ),
                    ListTile(
                      title: const Text('Language'),
                      subtitle: const Text('English'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showLanguageDialog(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Notifications Section
                _buildSectionCard(
                  title: 'Notifications',
                  icon: Icons.notifications,
                  children: [
                    ListTile(
                      title: const Text('Notification Settings'),
                      subtitle: const Text(
                        'Manage your notification preferences',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showNotificationSettings(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Business Settings Section
                _buildSectionCard(
                  title: 'Business',
                  icon: Icons.business,
                  children: [
                    ListTile(
                      title: const Text('Branch Management'),
                      subtitle: const Text('Manage branch locations'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _navigateToBranchManagement(),
                    ),
                    ListTile(
                      title: const Text('Business Hours'),
                      subtitle: const Text('Set operating hours'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showBusinessHoursDialog(),
                    ),
                    ListTile(
                      title: const Text('Tax Settings'),
                      subtitle: const Text('Configure tax rates'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showTaxSettingsDialog(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Security & Advanced Section
                _buildSectionCard(
                  title: 'Security & Advanced',
                  icon: Icons.security,
                  children: [
                    ListTile(
                      title: const Text('Notifications'),
                      subtitle: const Text(
                        'Push notifications, alerts, and summaries',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showNotificationSettings(),
                    ),
                    ListTile(
                      title: const Text('Security Settings'),
                      subtitle: const Text(
                        'PIN, biometrics, and data protection',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showSecuritySettings(),
                    ),
                    ListTile(
                      title: const Text('Sync & Offline'),
                      subtitle: const Text(
                        'Data sync and offline mode settings',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showSyncSettings(),
                    ),
                    ListTile(
                      title: const Text('Error Handling'),
                      subtitle: const Text('Error logging and crash reporting'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showErrorHandlingSettings(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Data & Privacy Section
                _buildSectionCard(
                  title: 'Data & Privacy',
                  icon: Icons.privacy_tip,
                  children: [
                    ListTile(
                      title: const Text('Data Export'),
                      subtitle: const Text('Export your business data'),
                      trailing: const Icon(Icons.download),
                      onTap: () => _exportData(),
                    ),
                    ListTile(
                      title: const Text('Privacy Policy'),
                      subtitle: const Text('View our privacy policy'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showPrivacyPolicy(),
                    ),
                    ListTile(
                      title: const Text('Terms of Service'),
                      subtitle: const Text('View terms of service'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showTermsOfService(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Backup & Sync Section
                _buildSectionCard(
                  title: 'Backup & Sync',
                  icon: Icons.backup,
                  children: [
                    ListTile(
                      title: const Text('Auto Backup'),
                      subtitle: const Text(
                        'Automatically backup data to cloud',
                      ),
                      trailing: Switch(
                        value: true,
                        onChanged: (value) => _toggleAutoBackup(value),
                      ),
                    ),
                    ListTile(
                      title: const Text('Manual Backup'),
                      subtitle: const Text('Backup data now'),
                      trailing: const Icon(Icons.backup),
                      onTap: () => _performManualBackup(),
                    ),
                    ListTile(
                      title: const Text('Restore Data'),
                      subtitle: const Text('Restore from previous backup'),
                      trailing: const Icon(Icons.restore),
                      onTap: () => _showRestoreDialog(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Support Section
                _buildSectionCard(
                  title: 'Support',
                  icon: Icons.help,
                  children: [
                    ListTile(
                      title: const Text('Help Center'),
                      subtitle: const Text('Get help and tutorials'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _openHelpCenter(),
                    ),
                    ListTile(
                      title: const Text('Contact Support'),
                      subtitle: const Text('Get in touch with our team'),
                      trailing: const Icon(Icons.email),
                      onTap: () => _contactSupport(),
                    ),
                    ListTile(
                      title: const Text('Report a Bug'),
                      subtitle: const Text('Help us improve the app'),
                      trailing: const Icon(Icons.bug_report),
                      onTap: () => _reportBug(),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // About Section
                _buildSectionCard(
                  title: 'About',
                  icon: Icons.info,
                  children: [
                    ListTile(
                      title: const Text('Version'),
                      subtitle: const Text('1.0.0 (Build 1)'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showVersionInfo(),
                    ),
                    ListTile(
                      title: const Text('What\'s New'),
                      subtitle: const Text('View recent updates'),
                      trailing: const Icon(Icons.new_releases),
                      onTap: () => _showWhatsNew(),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Sign Out Button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ElevatedButton(
                    onPressed: () => _signOut(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: const Text('Profile editing feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              leading: Radio(value: true, groupValue: true, onChanged: (_) {}),
            ),
            ListTile(
              title: const Text('Spanish'),
              leading: Radio(value: false, groupValue: true, onChanged: (_) {}),
            ),
            ListTile(
              title: const Text('French'),
              leading: Radio(value: false, groupValue: true, onChanged: (_) {}),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ErrorHandler.showInfoSnackBar(context, 'Language settings saved');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _navigateToBranchManagement() {
    context.go('/branch-management');
  }

  void _showBusinessHoursDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Business Hours'),
        content: const Text('Business hours configuration coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTaxSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tax Settings'),
        content: const Text('Tax configuration feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _exportData() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2)); // Simulate export

    setState(() => _isLoading = false);
    ErrorHandler.showSuccessSnackBar(
      context,
      'Data export initiated. You will receive an email when ready.',
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'FlyingMarket Privacy Policy\n\n'
            'We respect your privacy and are committed to protecting your personal data. '
            'This privacy policy will inform you about how we look after your personal data '
            'when you visit our app and tell you about your privacy rights.\n\n'
            'Data Collection:\n'
            '• We collect information you provide directly to us\n'
            '• Usage information and device data\n'
            '• Location data when permitted\n\n'
            'Data Usage:\n'
            '• To provide and improve our services\n'
            '• To communicate with you\n'
            '• To ensure security and prevent fraud\n\n'
            'Your Rights:\n'
            '• Access your personal data\n'
            '• Correct inaccurate data\n'
            '• Delete your data\n'
            '• Data portability\n\n'
            'Contact us at privacy@flyingmarket.com for any privacy concerns.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'FlyingMarket Terms of Service\n\n'
            'By using FlyingMarket, you agree to these terms and conditions.\n\n'
            'Service Usage:\n'
            '• You must be 18 years or older to use this service\n'
            '• You are responsible for maintaining account security\n'
            '• You must not misuse our services\n\n'
            'Business Responsibilities:\n'
            '• Accurate product information\n'
            '• Compliance with local laws\n'
            '• Timely order fulfillment\n\n'
            'Liability:\n'
            '• Service provided "as is"\n'
            '• Limited liability for service interruptions\n'
            '• No warranty on third-party integrations\n\n'
            'Contact us at legal@flyingmarket.com for legal questions.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _toggleAutoBackup(bool value) {
    ErrorHandler.showInfoSnackBar(
      context,
      value ? 'Auto backup enabled' : 'Auto backup disabled',
    );
  }

  void _performManualBackup() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2)); // Simulate backup

    setState(() => _isLoading = false);
    ErrorHandler.showSuccessSnackBar(
      context,
      'Manual backup completed successfully',
    );
  }

  void _showRestoreDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Data'),
        content: const Text(
          'This will restore your data from the most recent backup. '
          'Current data will be overwritten. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _performRestore();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _performRestore() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 3)); // Simulate restore

    setState(() => _isLoading = false);
    ErrorHandler.showSuccessSnackBar(context, 'Data restored successfully');
  }

  void _openHelpCenter() {
    ErrorHandler.showInfoSnackBar(context, 'Opening help center...');
  }

  void _contactSupport() {
    ErrorHandler.showInfoSnackBar(context, 'Opening support contact...');
  }

  void _reportBug() {
    ErrorHandler.showInfoSnackBar(context, 'Opening bug report form...');
  }

  void _showVersionInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Version Information'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            Text('Build: 1'),
            Text('Release Date: January 2024'),
            SizedBox(height: 16),
            Text('Features in this version:'),
            Text('• Advanced analytics dashboard'),
            Text('• Customer management system'),
            Text('• AI-powered recommendations'),
            Text('• Enhanced notifications'),
            Text('• Dark/light theme support'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showWhatsNew() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('What\'s New'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Version 1.0.0 - Phase 4 Features',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('🎯 Advanced Analytics'),
              Text('• Real-time business metrics'),
              Text('• Sales trend analysis'),
              Text('• Inventory optimization insights'),
              SizedBox(height: 8),
              Text('👥 Customer Management'),
              Text('• Complete customer profiles'),
              Text('• Loyalty point system'),
              Text('• Purchase history tracking'),
              SizedBox(height: 8),
              Text('🤖 AI Recommendations'),
              Text('• Smart product suggestions'),
              Text('• Restocking alerts'),
              Text('• Business insights'),
              SizedBox(height: 8),
              Text('📱 Enhanced Notifications'),
              Text('• Customizable preferences'),
              Text('• Role-based alerts'),
              Text('• Automated summaries'),
              SizedBox(height: 8),
              Text('🎨 UI/UX Improvements'),
              Text('• Dark/light theme toggle'),
              Text('• Enhanced animations'),
              Text('• Better error handling'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _signOut() async {
    final confirmed = await ErrorHandler.showConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmText: 'Sign Out',
      confirmColor: Colors.red,
    );

    if (confirmed == true && mounted) {
      try {
        // Use the auth provider to handle logout properly
        await ref.read(currentUserProvider.notifier).logout();

        // Navigate to login screen and clear the navigation stack
        if (mounted) {
          context.go('/login');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to sign out: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showNotificationSettings() {
    context.go('/notification-settings');
  }

  void _showSecuritySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Security features available:'),
            SizedBox(height: 16),
            Text('🔒 PIN protection'),
            Text('🔐 Biometric authentication'),
            Text('🛡️ Data encryption'),
            Text('📝 Security audit logging'),
            Text('⏰ Session timeout'),
            SizedBox(height: 16),
            Text(
              'Full security configuration will be available in production.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSyncSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sync & Offline Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sync and offline features:'),
            SizedBox(height: 16),
            Text('📱 Offline mode support'),
            Text('🔄 Auto-sync when online'),
            Text('⚡ Background sync'),
            Text('🔀 Conflict resolution'),
            Text('📋 Sync queue management'),
            SizedBox(height: 16),
            Text(
              'Offline capabilities are built-in and work automatically.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showErrorHandlingSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Handling Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Error handling features:'),
            SizedBox(height: 16),
            Text('📊 Error logging'),
            Text('💥 Crash reporting'),
            Text('🔔 User-friendly error messages'),
            Text('📈 Error analytics'),
            Text('🛠️ Automatic error recovery'),
            SizedBox(height: 16),
            Text(
              'Error handling is active and helps improve app stability.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
