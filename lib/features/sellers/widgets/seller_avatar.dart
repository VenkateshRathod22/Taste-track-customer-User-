import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

class SellerAvatar extends StatelessWidget {
  const SellerAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 40,
    this.verified = false,
    this.borderWidth = 2,
    this.primaryStyle = false,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final bool verified;
  final double borderWidth;
  final bool primaryStyle;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    final capitals =
        name.split(RegExp(r'(?=[A-Z])')).where((p) => p.isNotEmpty).toList();
    if (capitals.length >= 2) {
      return '${capitals.first[0]}${capitals[1][0]}'.toUpperCase();
    }
    if (name.length >= 2) return name.substring(0, 2).toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    // The ring is painted over the logo (foregroundDecoration): a border on
    // the decoration would pad the image in and leave a white margin.
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: RapidColors.accentSoft,
        shape: BoxShape.circle,
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: RapidColors.surface, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _initialsLabel(),
            )
          : _initialsLabel(),
    );
  }

  Widget _initialsLabel() {
    return Center(
      child: Text(
        _initials,
        style: RapidTextStyles.captionBold.copyWith(
          color: primaryStyle ? RapidColors.primary : RapidColors.ink,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class SellerVerifiedIcon extends StatelessWidget {
  const SellerVerifiedIcon({super.key, this.size = 14});

  final double size;

  @override
  Widget build(BuildContext context) {
    return PhosphorIcon(
      PhosphorIconsFill.sealCheck,
      size: size,
      color: RapidColors.accentStrong,
      semanticLabel: context.l10n.storeVerified,
    );
  }
}
