import 'package:flutter/material.dart';

import '../config/api_config.dart';

String? resolveMediaUrl(String? value) {
  if (value == null || value.isEmpty) return null;

  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }

  if (value.startsWith('/')) {
    return '${ApiConfig.baseUrl}$value';
  }

  return value;
}

Color? parseHexColor(String? value) {
  if (value == null || value.isEmpty) return null;

  var hex = value.replaceFirst('#', '');
  if (hex.length == 6) {
    hex = 'FF$hex';
  }
  if (hex.length != 8) return null;

  final parsed = int.tryParse(hex, radix: 16);
  if (parsed == null) return null;

  return Color(parsed);
}

List<T> parseList<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) mapper,
) {
  if (value is! List) return const [];

  return value
      .whereType<Map>()
      .map((item) => mapper(Map<String, dynamic>.from(item)))
      .toList();
}
