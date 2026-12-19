import 'package:flutter/material.dart';

import '../models/periodic_element.dart';

class BlockStyle {
  const BlockStyle({required this.border, required this.background, required this.number});
  final Color border;
  final Color background;
  final Color number;
}

class AppColors {
  static const text = Color(0xFFF1EBEB);
  static const textMuted = Color(0xFF8A98A5);
  static const dialog = Color(0xFF0D1721);
  static const parent = Color(0xFF14222E);
  static const child = Color(0xFF1A2C39);
  static const dot = Color(0xFF5C857E);

  static const gradient = [Color(0xFF6D83D0), Color(0xFFD0BB6D), Color(0xFF6D83D0)];

  static BlockStyle blockStyle(Block b) {
    switch (b) {
      case Block.s: // در style.css کلاس Red (بنفش)
        return const BlockStyle(border: Color(0xFF9875C5), background: Color(0xA630243F), number: Color(0xFFB69ADD));
      case Block.p: // Blue
        return const BlockStyle(border: Color(0xFF39AFC0), background: Color(0xA615343B), number: Color(0xFF65C9D5));
      case Block.d: // Green
        return const BlockStyle(border: Color(0xFF579B75), background: Color(0xA61D382B), number: Color(0xFF83C99B));
      case Block.f: // Yellow
        return const BlockStyle(border: Color(0xFFC5A64E), background: Color(0xA640371F), number: Color(0xFFE2C875));
    }
  }
}
