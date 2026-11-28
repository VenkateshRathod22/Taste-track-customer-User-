import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../sellers/widgets/seller_avatar.dart';

class ChatSellerAvatar extends StatelessWidget {
  const ChatSellerAvatar({
    super.key,
    required this.name,
    this.size = 48,
    this.online = false,
    this.verified = false,
    this.primaryStyle = false,
  });

  final String name;
  final double size;
  final bool online;
  final bool verified;
  final bool primaryStyle;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SellerAvatar(
          name: name,
          size: size,
          verified: verified,
          primaryStyle: primaryStyle,
        ),
        if (online)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.27,
              height: size * 0.27,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                shape: BoxShape.circle,
                border: Border.all(color: RapidColors.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
