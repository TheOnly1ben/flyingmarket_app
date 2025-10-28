import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// FlyingMarket App Icon Creator
/// Run this to create a screenshot of the app icon design
class AppIconCreator extends StatelessWidget {
  const AppIconCreator({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlyingMarket App Icon Creator',
      home: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('App Icon Creator'),
          backgroundColor: const Color(0xFF1976D2),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              onPressed: () => _showInstructions(context),
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'FlyingMarket App Icon',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 24),

              // App Icon Container - Screenshot this area
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(120),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 16,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.flight_takeoff,
                      size: 120,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: () => _copyInstructions(),
                icon: const Icon(Icons.copy),
                label: const Text('Copy Instructions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📸 Instructions:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '1. Take a screenshot of the white circular icon above\n'
                      '2. Crop it to be exactly square (1024x1024 recommended)\n'
                      '3. Save it as: assets/icons/app_icon.png\n'
                      '4. Run: flutter pub get\n'
                      '5. Run: dart run flutter_launcher_icons:main\n'
                      '6. This will generate all platform-specific icons automatically!',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Create App Icon'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '📱 Steps to generate your app icon:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('1. Screenshot the circular icon design above'),
              SizedBox(height: 6),
              Text('2. Crop it to be perfectly square (1024x1024px)'),
              SizedBox(height: 6),
              Text('3. Save as: assets/icons/app_icon.png'),
              SizedBox(height: 6),
              Text('4. Run: flutter pub get'),
              SizedBox(height: 6),
              Text('5. Run: dart run flutter_launcher_icons:main'),
              SizedBox(height: 12),
              Text(
                '✨ This will automatically generate all the required icon sizes for Android, iOS, and Web!',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  void _copyInstructions() {
    const instructions = '''
FlyingMarket App Icon Setup:

1. Take a screenshot of the circular icon design
2. Crop it to be exactly square (1024x1024 recommended)
3. Save it as: assets/icons/app_icon.png
4. Run: flutter pub get
5. Run: dart run flutter_launcher_icons:main

This will generate all platform-specific icons automatically!
''';

    Clipboard.setData(const ClipboardData(text: instructions));
  }
}

void main() {
  runApp(const AppIconCreator());
}
