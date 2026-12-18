class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.title,
    this.badgeText,
    this.subtitle,
    required this.overlayEnabled,
    required this.overlayGradient,
    required this.overlayPosition,
    required this.placement,
    this.categoryId,
    required this.imageUrl,
    required this.imageWidth,
    required this.imageHeight,
    required this.linkType,
    this.linkTarget,
    required this.sortOrder,
  });

  final int id;
  final String title;
  final String? badgeText;
  final String? subtitle;
  final bool overlayEnabled;
  final bool overlayGradient;
  final String overlayPosition;
  final String placement;
  final int? categoryId;
  final String imageUrl;
  final int imageWidth;
  final int imageHeight;
  final String linkType;
  final String? linkTarget;
  final int sortOrder;

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    int readInt(dynamic value, [int fallback = 0]) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse('$value') ?? fallback;
    }

    bool readBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      return value == '1' || value == 'true';
    }

    String? readNullableString(dynamic value) {
      final result = value?.toString().trim();
      return result == null || result.isEmpty ? null : result;
    }

    return HomeBanner(
      id: readInt(json['id']),
      title: json['title']?.toString() ?? '',
      badgeText: readNullableString(json['badge_text']),
      subtitle: readNullableString(json['subtitle']),
      overlayEnabled: readBool(json['overlay_enabled']),
      overlayGradient: readBool(json['overlay_gradient']),
      overlayPosition: json['overlay_position']?.toString() ?? 'bottom_left',
      placement: json['placement']?.toString() ?? '',
      categoryId:
          json['category_id'] == null ? null : readInt(json['category_id']),
      imageUrl: json['image_url']?.toString() ?? '',
      imageWidth: readInt(json['image_width'], 358),
      imageHeight: readInt(json['image_height'], 168),
      linkType: json['link_type']?.toString() ?? '',
      linkTarget: readNullableString(json['link_target']),
      sortOrder: readInt(json['sort_order']),
    );
  }

  double get aspectRatio {
    if (imageWidth <= 0 || imageHeight <= 0) {
      return 358 / 168;
    }
    return imageWidth / imageHeight;
  }
}
