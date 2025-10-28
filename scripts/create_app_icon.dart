import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

void main() async {
  print('Creating app icon to match splash screen...');

  // Create a simple app icon that matches the splash screen design
  // We'll create a programmatic icon using basic graphics
  await createAppIcon();

  print('App icon created successfully!');
  print('Run: dart run flutter_launcher_icons:main');
}

Future<void> createAppIcon() async {
  const int size = 1024;
  const int centerX = size ~/ 2;
  const int centerY = size ~/ 2;
  const int circleRadius = size ~/ 2 - 50; // Leave some padding

  // Create a simple bitmap-like representation
  // This is a basic implementation - in production you'd use a proper image library

  // For now, let's create a simple SVG that can be converted to PNG
  final svgContent =
      '''
<svg width="$size" height="$size" xmlns="http://www.w3.org/2000/svg">
  <!-- Blue background circle -->
  <circle cx="$centerX" cy="$centerY" r="$circleRadius" fill="#1976D2" stroke="none"/>
  
  <!-- White inner circle -->
  <circle cx="$centerX" cy="$centerY" r="${circleRadius - 100}" fill="white" stroke="none"/>
  
  <!-- Flight takeoff icon representation -->
  <!-- This is a simplified version of the flight_takeoff icon -->
  <g transform="translate($centerX, $centerY)" fill="#1976D2">
    <!-- Airplane body -->
    <path d="M -40 -10 L 40 -5 L 35 5 L -40 10 Z" fill="#1976D2"/>
    
    <!-- Left wing -->
    <path d="M -20 -10 L -60 -30 L -50 -25 L -15 -5 Z" fill="#1976D2"/>
    
    <!-- Right wing -->
    <path d="M 10 -5 L 50 -20 L 60 -15 L 15 0 Z" fill="#1976D2"/>
    
    <!-- Tail -->
    <path d="M 30 5 L 45 20 L 35 15 L 25 10 Z" fill="#1976D2"/>
    
    <!-- Take-off line -->
    <line x1="-80" y1="25" x2="80" y2="25" stroke="#1976D2" stroke-width="4" stroke-dasharray="8,4"/>
  </g>
</svg>
''';

  // Save the SVG file
  final svgFile = File('assets/icons/app_icon.svg');
  await svgFile.writeAsString(svgContent);

  print('SVG icon created. You can:');
  print('1. Open assets/icons/app_icon.svg in a browser');
  print('2. Take a screenshot or use an online SVG to PNG converter');
  print('3. Save as app_icon.png (1024x1024) in the same folder');
  print('4. Or use the simple fallback option below...');

  // Create a simple fallback bitmap
  await createSimpleBitmap();
}

Future<void> createSimpleBitmap() async {
  // Create a simple text-based representation for fallback
  const size = 512; // Smaller for simplicity

  // Create a simple bitmap using text characters
  final List<String> bitmap = [];

  for (int y = 0; y < size; y++) {
    String row = '';
    for (int x = 0; x < size; x++) {
      final double distanceFromCenter = math.sqrt(
        math.pow(x - size / 2, 2) + math.pow(y - size / 2, 2),
      );

      if (distanceFromCenter < size / 2 - 20) {
        // Inside the circle
        if (distanceFromCenter < size / 2 - 100) {
          // Inner white area - represent with airplane
          if ((x > size / 2 - 50 && x < size / 2 + 50) &&
              (y > size / 2 - 10 && y < size / 2 + 10)) {
            row += '✈'; // Airplane emoji
          } else {
            row += '⚪'; // White circle
          }
        } else {
          row += '🔵'; // Blue circle
        }
      } else {
        row += '⬜'; // Transparent/white
      }
    }
    bitmap.add(row);
  }

  // Save as text representation (for reference)
  final textFile = File('assets/icons/app_icon_reference.txt');
  await textFile.writeAsString(bitmap.join('\n'));

  print('Created reference file: assets/icons/app_icon_reference.txt');
  print('This shows the general layout of your icon.');
}
