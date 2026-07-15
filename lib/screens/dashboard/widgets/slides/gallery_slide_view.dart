import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../idle_slideshow.dart';

/// Full-screen Apple iOS StandBy inspired Photo & Video Gallery Showcase.
/// Displays a collage of up to 4 photos/videos with captions.
/// Adapts to Light and Dark Apple StandBy themes.
class GallerySlideView extends StatelessWidget {
  const GallerySlideView({super.key, required this.slide});

  final SlideItem slide;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final urls = slide.galleryUrls;
    final captions = slide.galleryCaptions;
    final isVideos = slide.galleryIsVideo;

    if (urls.isEmpty) {
      return Center(
        child: Text(
          'Empty Gallery Showcase',
          style: TextStyle(color: isLight ? Colors.black54 : Colors.white54),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.4,
          colors: isLight
              ? [const Color(0xFFF5F8FC), const Color(0xFFE2E8F0)]
              : [const Color(0xFF161224), const Color(0xFF06040A)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 60),
      child: Column(
        children: [
          // Header Banner
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFBF5AF2).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBF5AF2)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.photo_library_rounded,
                        color: Color(0xFFBF5AF2), size: 24),
                    SizedBox(width: 10),
                    Text(
                      'OFFICE HIGHLIGHTS & GALLERY SHOWCASE',
                      style: TextStyle(
                        color: Color(0xFFBF5AF2),
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (slide.title.isNotEmpty)
                Text(
                  slide.title,
                  style: TextStyle(
                    color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),

          // Gallery Grid
          Expanded(
            child: _buildGalleryLayout(
                context, urls, captions, isVideos, isLight),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryLayout(
    BuildContext context,
    List<String> urls,
    List<String> captions,
    List<bool> isVideos,
    bool isLight,
  ) {
    if (urls.length == 1) {
      return _GalleryCard(
        url: urls[0],
        caption: captions.isNotEmpty ? captions[0] : '',
        isVideo: isVideos.isNotEmpty ? isVideos[0] : false,
        isLight: isLight,
      );
    }
    if (urls.length == 2) {
      return Row(
        children: [
          Expanded(
            child: _GalleryCard(
              url: urls[0],
              caption: captions.isNotEmpty ? captions[0] : '',
              isVideo: isVideos.isNotEmpty ? isVideos[0] : false,
              isLight: isLight,
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: _GalleryCard(
              url: urls[1],
              caption: captions.length > 1 ? captions[1] : '',
              isVideo: isVideos.length > 1 ? isVideos[1] : false,
              isLight: isLight,
            ),
          ),
        ],
      );
    }
    if (urls.length == 3) {
      return Row(
        children: [
          Expanded(
            flex: 6,
            child: _GalleryCard(
              url: urls[0],
              caption: captions.isNotEmpty ? captions[0] : '',
              isVideo: isVideos.isNotEmpty ? isVideos[0] : false,
              isLight: isLight,
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Expanded(
                  child: _GalleryCard(
                    url: urls[1],
                    caption: captions.length > 1 ? captions[1] : '',
                    isVideo: isVideos.length > 1 ? isVideos[1] : false,
                    isLight: isLight,
                  ),
                ),
                const SizedBox(height: 32),
                Expanded(
                  child: _GalleryCard(
                    url: urls[2],
                    caption: captions.length > 2 ? captions[2] : '',
                    isVideo: isVideos.length > 2 ? isVideos[2] : false,
                    isLight: isLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // 4 items
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _GalleryCard(
                  url: urls[0],
                  caption: captions.isNotEmpty ? captions[0] : '',
                  isVideo: isVideos.isNotEmpty ? isVideos[0] : false,
                  isLight: isLight,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _GalleryCard(
                  url: urls[1],
                  caption: captions.length > 1 ? captions[1] : '',
                  isVideo: isVideos.length > 1 ? isVideos[1] : false,
                  isLight: isLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _GalleryCard(
                  url: urls[2],
                  caption: captions.length > 2 ? captions[2] : '',
                  isVideo: isVideos.length > 2 ? isVideos[2] : false,
                  isLight: isLight,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _GalleryCard(
                  url: urls[3],
                  caption: captions.length > 3 ? captions[3] : '',
                  isVideo: isVideos.length > 3 ? isVideos[3] : false,
                  isLight: isLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({
    required this.url,
    required this.caption,
    required this.isVideo,
    required this.isLight,
  });

  final String url;
  final String caption;
  final bool isVideo;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isLight ? Colors.white : const Color(0xFF1F1535),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(
          color: isLight
              ? Colors.black.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.12),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.08 : 0.35),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          fit: StackFit.expand,
          children: [
            isVideo
                ? SlideVideoPlayerWidget(url: url)
                : Image.network(url, fit: BoxFit.cover),
            if (caption.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      color: isLight
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.black.withValues(alpha: 0.65),
                      child: Text(
                        caption,
                        style: TextStyle(
                          color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Standalone looping video player for slides and gallery items.
class SlideVideoPlayerWidget extends StatefulWidget {
  const SlideVideoPlayerWidget({super.key, required this.url});
  final String url;

  @override
  State<SlideVideoPlayerWidget> createState() => _SlideVideoPlayerWidgetState();
}

class _SlideVideoPlayerWidgetState extends State<SlideVideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..setLooping(true)
      ..setVolume(0.0) // muted on TV dashboard for clean background
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _initialized = true);
          _controller.play();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white24),
        ),
      );
    }
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: _controller.value.size.width,
        height: _controller.value.size.height,
        child: VideoPlayer(_controller),
      ),
    );
  }
}
