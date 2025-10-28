import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'dart:io';
import 'dart:typed_data';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await createAppIconPng();
}

Future<void> createAppIconPng() async {
  print('Creating PNG app icon...');

  // Create a custom painter that matches the splash screen
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const size = 1024.0;

  // Draw the icon
  final paint = Paint();

  // Blue background circle
  paint.color = const Color(0xFF1976D2);
  canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 50, paint);

  // White inner circle
  paint.color = Colors.white;
  canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 150, paint);

  // Draw airplane icon (simplified)
  paint.color = const Color(0xFF1976D2);
  paint.strokeWidth = 8;
  paint.style = PaintingStyle.stroke;
  paint.strokeCap = StrokeCap.round;

  final path = Path();
  const center = Offset(size / 2, size / 2);

  // Airplane body
  path.moveTo(center.dx - 80, center.dy);
  path.lineTo(center.dx + 80, center.dy - 20);
  path.lineTo(center.dx + 60, center.dy + 20);
  path.lineTo(center.dx - 80, center.dy);

  // Wings
  path.moveTo(center.dx - 20, center.dy - 10);
  path.lineTo(center.dx - 60, center.dy - 50);

  path.moveTo(center.dx + 20, center.dy - 5);
  path.lineTo(center.dx + 60, center.dy - 30);

  // Tail
  path.moveTo(center.dx + 40, center.dy + 10);
  path.lineTo(center.dx + 70, center.dy + 40);

  paint.style = PaintingStyle.fill;
  canvas.drawPath(path, paint);

  // Convert to image
  final picture = recorder.endRecording();
  final img = await picture.toImage(size.toInt(), size.toInt());
  final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
  final bytes = byteData!.buffer.asUint8List();

  // Save to file
  final file = File('assets/icons/app_icon.png');
  await file.writeAsBytes(bytes);

  print('PNG icon created at: assets/icons/app_icon.png');
  print('You can now run: dart run flutter_launcher_icons:main');
}
