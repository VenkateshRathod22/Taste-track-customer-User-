import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/i18n/l10n.dart';

/// Full-screen, swipeable, pinch-to-zoom viewer for review photos.
class ReviewPhotoViewer extends StatefulWidget {
  const ReviewPhotoViewer({super.key, required this.photos, this.initial = 0});

  final List<String> photos;
  final int initial;

  static Future<void> open(List<String> photos, {int initial = 0}) async {
    if (photos.isEmpty) return;
    await Get.to<void>(
        () => ReviewPhotoViewer(photos: photos, initial: initial),
        fullscreenDialog: true,
        transition: Transition.fadeIn);
  }

  @override
  State<ReviewPhotoViewer> createState() => _ReviewPhotoViewerState();
}

class _ReviewPhotoViewerState extends State<ReviewPhotoViewer> {
  late final PageController _controller =
      PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: context.l10n.commonClose,
          icon: const PhosphorIcon(PhosphorIconsRegular.x, color: Colors.white),
          onPressed: Get.back,
        ),
        title: Text(
          context.l10n.engReviewPhoto(_index + 1, widget.photos.length),
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: Image.network(
              widget.photos[i],
              fit: BoxFit.contain,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const Center(
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2)),
              errorBuilder: (_, __, ___) => const PhosphorIcon(
                  PhosphorIconsRegular.imageBroken,
                  color: Colors.white54,
                  size: 48),
            ),
          ),
        ),
      ),
    );
  }
}
