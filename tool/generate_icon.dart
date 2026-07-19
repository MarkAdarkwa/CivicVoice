import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Fill with brand blue background
  final bgColor = img.ColorRgba8(26, 115, 232, 255);
  img.fill(image, color: bgColor);

  // Draw rounded corners by making corners transparent then filling
  // Actually, for Android adaptive icons, a square is fine — the OS applies the mask.

  // Draw the record_voice_over icon shape (simplified):
  // - A person's head (circle)
  // - A person's body (arc/shoulders)
  // - Sound waves (arcs to the right)

  final white = img.ColorRgba8(255, 255, 255, 255);
  final centerX = size ~/ 2 - 80;
  final centerY = size ~/ 2;

  // Head - circle at top
  _fillCircle(image, centerX - 60, centerY - 120, 90, white);

  // Body/shoulders - ellipse below head
  _fillCircle(image, centerX - 60, centerY + 80, 140, white);
  // Cut off the bottom half by drawing background over the lower part
  img.fillRect(image, x1: 0, y1: centerY + 140, x2: size, y2: size, color: bgColor);
  // Cut the top of the body arc
  img.fillRect(image, x1: 0, y1: 0, x2: size, y2: centerY - 10, color: bgColor);
  // Redraw the head on top
  _fillCircle(image, centerX - 60, centerY - 120, 90, white);

  // Sound waves - 3 arcs on the right side
  _drawArc(image, centerX + 140, centerY - 60, 80, white, 3);
  _drawArc(image, centerX + 140, centerY - 60, 140, white, 3);
  _drawArc(image, centerX + 140, centerY - 60, 200, white, 3);

  final outFile = File('assets/icon/app_icon.png');
  outFile.createSync(recursive: true);
  outFile.writeAsBytesSync(img.encodePng(image));
  // ignore: avoid_print
  print('Icon generated: ${outFile.path}');
}

void _fillCircle(img.Image image, int cx, int cy, int radius, img.Color color) {
  for (int y = -radius; y <= radius; y++) {
    for (int x = -radius; x <= radius; x++) {
      if (x * x + y * y <= radius * radius) {
        final px = cx + x;
        final py = cy + y;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          image.setPixel(px, py, color);
        }
      }
    }
  }
}

void _drawArc(img.Image image, int cx, int cy, int radius, img.Color color, int thickness) {
  for (int t = -thickness; t <= thickness; t++) {
    final r = radius + t;
    for (double angle = -pi / 3; angle <= pi / 3; angle += 0.002) {
      final px = cx + (r * cos(angle)).round();
      final py = cy + (r * sin(angle)).round();
      if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
        image.setPixel(px, py, color);
      }
    }
  }
}
