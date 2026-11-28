import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../data/sellers.dart';

/// A seller's cover art, falling back to the store's brand colour and a
/// storefront glyph.
///
/// Every card that shows a store cover needs the same three behaviours — use
/// `coverUrl` when there is one, fall back when there is not, and fall back
/// again when the download fails — so they share this rather than each
/// re-implementing it. Sized to fill its parent; give it a bounded box.
class SellerCoverImage extends StatelessWidget {
  const SellerCoverImage({
    super.key,
    required this.seller,
    this.iconSize = 40,
  });

  final Seller seller;

  /// Size of the storefront glyph shown when there is no usable image.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final coverUrl = seller.coverUrl;

    if (coverUrl == null || coverUrl.isEmpty) return _fallback();

    return Image.network(
      coverUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return ColoredBox(
      color: seller.soft,
      child: Center(
        child: PhosphorIcon(
          PhosphorIconsFill.storefront,
          size: iconSize,
          color: seller.color.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
