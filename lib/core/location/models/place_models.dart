import '../../config/app_config_controller.dart';

class PlacePrediction {
  const PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    this.secondaryText,
  });

  final String placeId;
  final String description;
  final String mainText;
  final String? secondaryText;

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      placeId: json['place_id'] as String? ?? '',
      description: json['description'] as String? ?? '',
      mainText:
          json['main_text'] as String? ?? json['description'] as String? ?? '',
      secondaryText: json['secondary_text'] as String?,
    );
  }
}

class ResolvedPlace {
  const ResolvedPlace({
    this.placeId,
    required this.formattedAddress,
    required this.line1,
    this.line2,
    required this.city,
    this.state,
    this.postalCode,
    required this.country,
    required this.lat,
    required this.lng,
  });

  final String? placeId;
  final String formattedAddress;
  final String line1;
  final String? line2;
  final String city;
  final String? state;
  final String? postalCode;
  final String country;
  final double lat;
  final double lng;

  String get subtitle {
    final parts = <String>[
      if (line2 != null && line2!.isNotEmpty) line2!,
      city,
      if (state != null && state!.isNotEmpty) state!,
    ];
    return parts.join(', ');
  }

  factory ResolvedPlace.fromJson(Map<String, dynamic> json) {
    return ResolvedPlace(
      placeId: json['place_id'] as String?,
      formattedAddress: json['formatted_address'] as String? ?? '',
      line1: json['line1'] as String? ?? '',
      line2: json['line2'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String?,
      postalCode: json['postal_code'] as String?,
      country: _countryOr(json['country']),
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.line1,
    this.line2,
    this.building,
    this.floor,
    this.apartment,
    required this.city,
    this.state,
    this.postalCode,
    required this.country,
    this.lat,
    this.lng,
    this.notes,
    this.isDefault = false,
  });

  final int id;
  final String label;
  final String line1;
  final String? line2;

  /// Building / tower, floor and flat — what a rider needs at the door.
  final String? building;
  final String? floor;
  final String? apartment;
  final String city;
  final String? state;
  final String? postalCode;
  final String country;
  final double? lat;
  final double? lng;

  /// Rider-facing delivery note, e.g. "Leave at door".
  final String? notes;
  final bool isDefault;

  String get subtitle {
    final parts = <String>[
      line1,
      if (line2 != null && line2!.isNotEmpty) line2!,
      city,
    ];
    return parts.join(', ');
  }

  /// One line for checkout and the header.
  String get display => subtitle;

  /// Whether riders can be routed here (it has a pin).
  bool get hasPin => lat != null && lng != null;

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id'] as int? ?? 0,
      label: json['label'] as String? ?? 'Other',
      line1: json['line1'] as String? ?? '',
      line2: json['line2'] as String?,
      building: _blankToNull(json['building']),
      floor: _blankToNull(json['floor']),
      apartment: _blankToNull(json['apartment']),
      city: json['city'] as String? ?? '',
      state: json['state'] as String?,
      postalCode: json['postal_code'] as String?,
      country: _countryOr(json['country']),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }
}

/// The address's country, else the market the customer is ordering in —
/// never a hard-coded country.
String _countryOr(Object? value) {
  final code = value?.toString().trim() ?? '';
  return code.isNotEmpty ? code : AppConfigController.currentCountryCode;
}

String? _blankToNull(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}
