class DeliveryZone {
  const DeliveryZone({
    required this.id,
    required this.name,
    required this.slug,
    required this.city,
    required this.country,
    this.isActive = true,
    this.centerLat,
    this.centerLng,
    this.marketId,
    this.boundary = const [],
  });

  final int id;
  final String name;
  final String slug;
  final String city;
  final String country;
  final bool isActive;

  /// The zone's centroid — where a map opens before the customer picks a
  /// spot. Null for a zone with no drawn boundary.
  final double? centerLat;
  final double? centerLng;

  /// The market the zone belongs to (`market.id`).
  final int? marketId;

  /// The drawn delivery area, when the list was asked for it
  /// (`include_boundary=1`) — the set-location map shades it and checks
  /// the pin against it. Not kept in the session copy.
  final List<({double lat, double lng})> boundary;

  /// Ray casting over [boundary]; false when there is none.
  bool contains(double lat, double lng) {
    if (boundary.length < 3) return false;
    var inside = false;
    for (var i = 0, j = boundary.length - 1; i < boundary.length; j = i++) {
      final a = boundary[i];
      final b = boundary[j];
      final crosses = (a.lat > lat) != (b.lat > lat) &&
          lng < (b.lng - a.lng) * (lat - a.lat) / (b.lat - a.lat) + a.lng;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  factory DeliveryZone.fromJson(Map<String, dynamic> json) {
    final centroid = json['centroid'];
    final market = json['market'];
    return DeliveryZone(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      centerLat: centroid is Map ? (centroid['lat'] as num?)?.toDouble() : null,
      centerLng: centroid is Map ? (centroid['lng'] as num?)?.toDouble() : null,
      marketId:
          market is Map ? market['id'] as int? : json['market_id'] as int?,
      boundary: [
        for (final p in (json['boundary'] as List? ?? const []))
          if (p is Map && p['lat'] is num && p['lng'] is num)
            (lat: (p['lat'] as num).toDouble(), lng: (p['lng'] as num).toDouble()),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'city': city,
        'country': country,
        'is_active': isActive,
        if (centerLat != null && centerLng != null)
          'centroid': {'lat': centerLat, 'lng': centerLng},
        if (marketId != null) 'market_id': marketId,
      };
}
