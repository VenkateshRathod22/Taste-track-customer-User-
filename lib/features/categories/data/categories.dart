import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/network/api_media.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.image,
    required this.label,
    required this.bg,
    this.numericId,
    this.featured = true,
  });

  /// Category slug used in routes and API paths.
  final String id;
  final int? numericId;
  final String image;
  final String label;
  final Color bg;
  final bool featured;

  bool get isNetworkImage =>
      image.startsWith('http://') || image.startsWith('https://');

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    final slug = json['slug'] as String? ?? '';
    final icon = resolveMediaUrl(json['icon'] as String?);
    final color = parseHexColor(json['color'] as String?);

    return CategoryItem(
      id: slug,
      numericId: json['id'] as int?,
      image: icon ?? 'assets/category/$slug.png',
      label: json['name'] as String? ?? slug,
      bg: color ?? const Color(0xFFF1F5F2),
      featured: true,
    );
  }

  factory CategoryItem.fromSubcategory(
    Map<String, dynamic> json,
    Color parentBg,
  ) {
    final slug = json['slug'] as String? ?? '';
    final color = parseHexColor(json['color'] as String?) ?? parentBg;

    return CategoryItem(
      id: slug,
      numericId: json['id'] as int?,
      image: resolveMediaUrl(json['icon'] as String?) ?? '',
      label: json['name'] as String? ?? slug,
      bg: color,
      featured: false,
    );
  }
}

/// Admin-picked category colours are light pastels; in dark mode they're
/// blended into the surface so ink text on top stays readable.
Color categoryTint(BuildContext context, Color color) {
  if (Theme.of(context).brightness != Brightness.dark) return color;
  return Color.alphaBlend(color.withValues(alpha: 0.22), RapidColors.surface2);
}
