import 'package:flutter/material.dart';

/// Parse a hex colour string (e.g. "#2E7D32" or "2E7D32") into a [Color].
/// Returns [fallback] when parsing fails.
Color parseHexColor(String? hex, {Color fallback = const Color(0xFF9CA3AF)}) {
  if (hex == null || hex.isEmpty) return fallback;
  hex = hex.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  return Color(int.tryParse(hex, radix: 16) ?? fallback.value);
}
