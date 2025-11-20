import 'dart:io';

import 'package:flutter/material.dart';

const List<List<Color>> _avatarGradientPalette = [
  [Color(0xFF14B8A6), Color(0xFF06B6D4)],
  [Color(0xFF8B5CF6), Color(0xFFEC4899)],
  [Color(0xFFF97316), Color(0xFFFACC15)],
  [Color(0xFF3B82F6), Color(0xFF06B6D4)],
  [Color(0xFF6366F1), Color(0xFF22D3EE)],
  [Color(0xFFEF4444), Color(0xFFF97316)],
];

String getInitials(String name, {int maxChars = 2}) {
  final cleaned = name.trim();
  if (cleaned.isEmpty) return '?';
  final parts = cleaned.split(RegExp(r'\s+'));
  final buffer = StringBuffer();
  for (final word in parts) {
    if (word.isEmpty) continue;
    buffer.write(word[0].toUpperCase());
    if (buffer.length >= maxChars) break;
  }
  final result = buffer.toString();
  return result.isEmpty ? cleaned[0].toUpperCase() : result;
}

LinearGradient getAvatarGradient(int index) {
  final colors = _avatarGradientPalette[index % _avatarGradientPalette.length];
  return LinearGradient(
    colors: colors,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ImageProvider? resolveAvatarImage(String? source) {
  if (source == null || source.isEmpty) return null;
  final trimmed = source.trim();
  if (trimmed.startsWith('http')) {
    return NetworkImage(trimmed);
  }
  final file = File(trimmed);
  if (file.existsSync()) {
    return FileImage(file);
  }
  return null;
}
