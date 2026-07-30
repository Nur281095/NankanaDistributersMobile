import 'package:flutter/material.dart';

/// Shadow presets matching the Figma `drop-shadow` effects.
abstract final class AppShadows {
  /// Subtle 1px shadow used on primary buttons and cards.
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0D000000), // rgba(0,0,0,0.05)
      offset: Offset(0, 1),
      blurRadius: 1,
    ),
  ];

  /// Elevated shadow used on the WhatsApp floating action button.
  static const List<BoxShadow> fab = [
    BoxShadow(
      color: Color(0x1A000000), // rgba(0,0,0,0.1)
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
  ];
}
