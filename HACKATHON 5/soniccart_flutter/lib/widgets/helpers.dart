import 'package:flutter/material.dart';

String labelToEmoji(String label) {
  switch (label) {
    case 'quiet_ambient': return '\u{1F33F}';
    case 'street_noise': return '\u{1F697}';
    case 'music': return '\u{1F3B5}';
    case 'nature_birds': return '\u{1F426}';
    case 'market_chaos': return '\u{1F3EA}';
    case 'religious_chants': return '\u{1F549}\u{FE0F}';
    case 'construction_noise': return '\u{1F3D7}\u{FE0F}';
    case 'water_flow': return '\u{1F4A7}';
    default: return '\u{1F50A}';
  }
}

Color labelToColor(String label) {
  switch (label) {
    case 'quiet_ambient': return const Color(0xFF00CEC9);
    case 'street_noise': return const Color(0xFFFF6B6B);
    case 'music': return const Color(0xFF6C5CE7);
    case 'nature_birds': return const Color(0xFF55EFC4);
    case 'market_chaos': return const Color(0xFFFECA57);
    case 'religious_chants': return const Color(0xFFFD79A8);
    case 'construction_noise': return const Color(0xFF636E72);
    case 'water_flow': return const Color(0xFF74B9FF);
    default: return const Color(0xFFDFE6E9);
  }
}

String formatLabel(String label) {
  return label.replaceAll('_', ' ').replaceAllMapped(
    RegExp(r' [a-z]'),
    (m) => m.group(0)!.toUpperCase(),
  );
}
