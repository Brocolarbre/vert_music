import 'dart:ui';

abstract final class ColorConverter {
  static String colorToHexadecimal(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  static Color hexadecimalToColor(String hexadecimal) {
    return Color(int.parse(hexadecimal.substring(1, 7), radix: 16) + 0xFF000000);
  }
}