import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';

/// FlyingMarket App Icon Generator
/// Generates app icons matching the splash screen design
class AppIconGenerator {
  /// Generate app icon with the same design as splash screen
  static Future<ui.Image> generateIcon({
    required double size,
    bool withShadow = true,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size / 2, size / 2);
    final radius = size * 0.45; // 90% of half size for padding

    // Background (if needed for iOS)
    if (withShadow) {
      final backgroundPaint = Paint()..color = Colors.transparent;
      canvas.drawRect(Rect.fromLTWH(0, 0, size, size), backgroundPaint);
    }

    // Shadow (if enabled)
    if (withShadow) {
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(center.translate(2, 2), radius, shadowPaint);
    }

    // Main circle background (white)
    final circlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, circlePaint);

    // Circle border (subtle)
    final borderPaint = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.01;
    canvas.drawCircle(center, radius, borderPaint);

    // Flight takeoff icon
    await _drawFlightIcon(canvas, center, size * 0.3, const Color(0xFF1976D2));

    final picture = recorder.endRecording();
    return await picture.toImage(size.toInt(), size.toInt());
  }

  /// Draw the flight takeoff icon
  static Future<void> _drawFlightIcon(
    Canvas canvas,
    Offset center,
    double iconSize,
    Color color,
  ) async {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeWidth = iconSize * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw a simplified flight takeoff icon
    final path = Path();
    final halfSize = iconSize / 2;

    // Main aircraft body
    path.moveTo(center.dx - halfSize * 0.8, center.dy);
    path.lineTo(center.dx + halfSize * 0.8, center.dy - halfSize * 0.1);

    // Wings
    path.moveTo(center.dx - halfSize * 0.2, center.dy);
    path.lineTo(center.dx - halfSize * 0.6, center.dy + halfSize * 0.4);

    path.moveTo(center.dx + halfSize * 0.1, center.dy - halfSize * 0.05);
    path.lineTo(center.dx + halfSize * 0.3, center.dy + halfSize * 0.3);

    // Tail
    path.moveTo(center.dx - halfSize * 0.7, center.dy + halfSize * 0.05);
    path.lineTo(center.dx - halfSize * 0.8, center.dy + halfSize * 0.3);

    // Front nose
    path.moveTo(center.dx + halfSize * 0.8, center.dy - halfSize * 0.1);
    path.lineTo(center.dx + halfSize * 0.9, center.dy - halfSize * 0.2);

    canvas.drawPath(path, paint..style = PaintingStyle.stroke);

    // Add some dots for detail
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(center.dx + halfSize * 0.4, center.dy - halfSize * 0.02),
      iconSize * 0.03,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + halfSize * 0.1, center.dy + halfSize * 0.02),
      iconSize * 0.025,
      dotPaint,
    );
  }

  /// Convert ui.Image to PNG bytes
  static Future<Uint8List> imageToPng(ui.Image image) async {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// Generate all required icon sizes for Android
  static Future<void> generateAndroidIcons() async {
    final sizes = {
      'mipmap-mdpi': 48,
      'mipmap-hdpi': 72,
      'mipmap-xhdpi': 96,
      'mipmap-xxhdpi': 144,
      'mipmap-xxxhdpi': 192,
    };

    for (final entry in sizes.entries) {
      final image = await generateIcon(size: entry.value.toDouble());
      final pngBytes = await imageToPng(image);

      // Print instructions since we can't directly save files
      print(
        '📱 Android ${entry.key}/ic_launcher.png (${entry.value}x${entry.value})',
      );
      print('   Size: ${pngBytes.length} bytes');
      print('   Path: android/app/src/main/res/${entry.key}/ic_launcher.png');
    }
  }

  /// Generate all required icon sizes for iOS
  static Future<void> generateiOSIcons() async {
    final sizes = {
      'Icon-App-20x20@1x.png': 20,
      'Icon-App-20x20@2x.png': 40,
      'Icon-App-20x20@3x.png': 60,
      'Icon-App-29x29@1x.png': 29,
      'Icon-App-29x29@2x.png': 58,
      'Icon-App-29x29@3x.png': 87,
      'Icon-App-40x40@1x.png': 40,
      'Icon-App-40x40@2x.png': 80,
      'Icon-App-40x40@3x.png': 120,
      'Icon-App-60x60@2x.png': 120,
      'Icon-App-60x60@3x.png': 180,
      'Icon-App-76x76@1x.png': 76,
      'Icon-App-76x76@2x.png': 152,
      'Icon-App-83.5x83.5@2x.png': 167,
      'Icon-App-1024x1024@1x.png': 1024,
    };

    for (final entry in sizes.entries) {
      final image = await generateIcon(
        size: entry.value.toDouble(),
        withShadow: false, // iOS handles shadows automatically
      );
      final pngBytes = await imageToPng(image);

      print('🍎 iOS ${entry.key} (${entry.value}x${entry.value})');
      print('   Size: ${pngBytes.length} bytes');
      print(
        '   Path: ios/Runner/Assets.xcassets/AppIcon.appiconset/${entry.key}',
      );
    }
  }

  /// Generate web icons
  static Future<void> generateWebIcons() async {
    final sizes = {
      'Icon-192.png': 192,
      'Icon-512.png': 512,
      'Icon-maskable-192.png': 192,
      'Icon-maskable-512.png': 512,
    };

    for (final entry in sizes.entries) {
      final image = await generateIcon(
        size: entry.value.toDouble(),
        withShadow: entry.key.contains('maskable') ? false : true,
      );
      final pngBytes = await imageToPng(image);

      print('🌐 Web ${entry.key} (${entry.value}x${entry.value})');
      print('   Size: ${pngBytes.length} bytes');
      print('   Path: web/icons/${entry.key}');
    }
  }
}

/// Demo widget to show the generated icon
class AppIconDemo extends StatelessWidget {
  const AppIconDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FlyingMarket App Icon Generator'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Show the icon as it appears in splash screen
            Container(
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
            const SizedBox(height: 32),
            const Text(
              'FlyingMarket',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'App Icon Design',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _generateIcons(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text('Generate All Icons'),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'This will generate app icons matching the splash screen design.\n'
                'Check the console for file paths and sizes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _generateIcons() async {
    print('\n🔥 Generating FlyingMarket App Icons...\n');

    await AppIconGenerator.generateAndroidIcons();
    print('\n');
    await AppIconGenerator.generateiOSIcons();
    print('\n');
    await AppIconGenerator.generateWebIcons();

    print('\n✅ Icon generation complete!');
    print(
      '📝 Use these specifications to create your icons with the design above.',
    );
  }
}

/// Run this to see the icon design and generate specifications
void main() {
  runApp(
    MaterialApp(
      title: 'FlyingMarket Icon Generator',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const AppIconDemo(),
    ),
  );
}
