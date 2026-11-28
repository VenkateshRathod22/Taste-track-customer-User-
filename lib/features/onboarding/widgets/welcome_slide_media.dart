import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../controllers/welcome_controller.dart';

/// One welcome slide's picture, full width from the top (the frames fade to
/// white at the bottom, so on tall phones the rest of the white page simply
/// continues them, and nothing at the sides is cropped): the poster
/// at once, then its muted loop fading in over it. Only the slide on screen
/// plays. A slide without a loop (or any slide under reduced motion) is the
/// still, given a slow drift so it doesn't feel frozen next to the others.
class WelcomeSlideMedia extends StatefulWidget {
  const WelcomeSlideMedia({
    super.key,
    required this.slide,
    required this.active,
  });

  final WelcomeSlide slide;

  /// The slide currently on screen.
  final bool active;

  @override
  State<WelcomeSlideMedia> createState() => _WelcomeSlideMediaState();
}

class _WelcomeSlideMediaState extends State<WelcomeSlideMedia>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _video;
  bool _ready = false;
  late final AnimationController _drift;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final asset = widget.slide.video;
    if (asset != null && !reduceMotion && _video == null) {
      _start(asset);
    }
    _syncDrift(reduceMotion);
  }

  @override
  void didUpdateWidget(WelcomeSlideMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active == widget.active) return;
    final video = _video;
    if (video != null && _ready) {
      if (widget.active) {
        // Each visit starts from the first frame, the same as the poster.
        video
          ..seekTo(Duration.zero)
          ..play();
      } else {
        video.pause();
      }
    }
    _syncDrift(MediaQuery.disableAnimationsOf(context));
  }

  Future<void> _start(String asset) async {
    final video = VideoPlayerController.asset(
      asset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _video = video;
    try {
      await video.initialize();
      await video.setLooping(true);
      await video.setVolume(0);
      if (!mounted) return;
      if (widget.active) await video.play();
      setState(() => _ready = true);
    } catch (_) {
      // The poster stays; a slide without its loop still works.
    }
  }

  /// The drift runs only for a still slide that's on screen.
  void _syncDrift(bool reduceMotion) {
    final still = widget.slide.video == null;
    if (still && widget.active && !reduceMotion) {
      if (!_drift.isAnimating) _drift.repeat(reverse: true);
    } else {
      _drift.stop();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poster = AnimatedBuilder(
      animation: _drift,
      builder: (context, child) => Transform.scale(
        // Anchored at the top, so the empty lower part does the moving.
        alignment: Alignment.topCenter,
        scale: 1 + 0.035 * Curves.easeInOut.transform(_drift.value),
        child: child,
      ),
      child: Image.asset(
        widget.slide.poster,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        gaplessPlayback: true,
      ),
    );

    final video = _video;
    return ColoredBox(
      color: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: [
          poster,
          if (video != null)
            AnimatedOpacity(
              opacity: _ready ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: _ready
                  ? FittedBox(
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: video.value.size.width,
                        height: video.value.size.height,
                        child: VideoPlayer(video),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
