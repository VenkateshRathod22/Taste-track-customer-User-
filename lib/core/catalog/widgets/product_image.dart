import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../features/search/data/search_products.dart';

Widget? productImageWidget(String? url, {BoxFit fit = BoxFit.fitHeight}) {
  if (url == null || url.isEmpty) return null;

  return Image.network(
    url,
    fit: fit,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
  );
}

Widget productCardImage(SearchProduct product) {
  return productImageWidget(product.imageUrl) ??
      ColoredBox(
        color: RapidColors.surface2,
        child: Center(
          child: SizedBox(
            width: 40,
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: RapidColors.border,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
            ),
          ),
        ),
      );
}
