import 'dart:async';
import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import 'slides/announcement_slide_view.dart';
import 'slides/birthday_slide_view.dart';
import 'slides/clock_weather_slide_view.dart';
import 'slides/gallery_slide_view.dart';
import 'slides/upcoming_slide_view.dart';

class SlideItem {
  final String id;
  final String type; // 'image', 'announcement', 'birthday', 'upcoming', 'clock_weather', 'gallery'
  final String imageUrl;
  final String caption;
  final bool enabled;
  final bool isStatic;
  final bool isVideo;

  // Announcement fields
  final String title;
  final String text;
  final String themeStyle;

  // Birthday / Staff of the Month fields
  final String celebrationType; // 'birthday', 'staff_of_month'
  final String awardMonthYear; // e.g. 'July 2026' or '2026-07'
  final String employeeName;
  final String photoUrl;
  final String department;
  final String message;
  final String layoutPreset; // 'dual_pane', 'top_down', 'split_card', 'hero_center'
  final String effect; // 'confetti', 'balloons', 'sparkles', 'none'

  // Upcoming Event fields
  final String eventDate;
  final String eventTime;
  final String eventLocation;
  final String eventCategory; // 'presentation', 'training', 'meeting', 'party'

  // Clock & Weather fields
  final String weatherCity;
  final String weatherTemp;
  final String weatherCondition; // 'Sunny', 'Cloudy', 'Rainy', 'Snowy'

  // Gallery Showcase fields
  final List<String> galleryUrls;
  final List<String> galleryCaptions;
  final List<bool> galleryIsVideo;

  const SlideItem({
    required this.id,
    this.type = 'image',
    this.imageUrl = '',
    this.caption = '',
    this.enabled = true,
    this.isStatic = false,
    this.isVideo = false,
    this.title = '',
    this.text = '',
    this.themeStyle = 'neon_orange',
    this.celebrationType = 'birthday',
    this.awardMonthYear = '',
    this.employeeName = '',
    this.photoUrl = '',
    this.department = '',
    this.message =
        'Wishing you a fantastic birthday and another wonderful year!',
    this.layoutPreset = 'dual_pane',
    this.effect = 'confetti',
    this.eventDate = '',
    this.eventTime = '',
    this.eventLocation = '',
    this.eventCategory = 'presentation',
    this.weatherCity = 'OFFICE HQ',
    this.weatherTemp = '24°C',
    this.weatherCondition = 'Sunny',
    this.galleryUrls = const [],
    this.galleryCaptions = const [],
    this.galleryIsVideo = const [],
  });
}

/// TV Slideshow controller supporting photo/video slides, full-screen announcements,
/// birthday celebrations, upcoming schedule cards, clock/weather panels, and galleries.
/// Supports pinning static items, configurable rotation intervals, and Light/Dark themes.
class IdleSlideshow extends StatefulWidget {
  const IdleSlideshow({
    super.key,
    required this.slides,
    this.durationSeconds = 10,
  });

  final List<SlideItem> slides;
  final int durationSeconds;

  @override
  State<IdleSlideshow> createState() => _IdleSlideshowState();
}

class _IdleSlideshowState extends State<IdleSlideshow> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startOrUpdateTimer();
  }

  @override
  void didUpdateWidget(IdleSlideshow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.durationSeconds != widget.durationSeconds) {
      _startOrUpdateTimer();
    }
  }

  void _startOrUpdateTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: widget.durationSeconds.clamp(5, 300)), (_) {
      if (!mounted) return;
      final enabledSlides = widget.slides.where((s) => s.enabled).toList();
      if (enabledSlides.isEmpty) return;
      // If any slide is pinned static, don't rotate
      if (enabledSlides.any((s) => s.isStatic)) return;

      setState(() => _index = (_index + 1) % enabledSlides.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabledSlides = widget.slides.where((s) => s.enabled).toList();
    if (enabledSlides.isEmpty) {
      return const _PlaceholderBrand();
    }

    // Check if any slide is pinned static by the admin
    final staticSlide = enabledSlides.where((s) => s.isStatic).firstOrNull;
    final slide = staticSlide ?? enabledSlides[_index % enabledSlides.length];

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 1000),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey('${slide.id}_${slide.type}'),
        child: _buildSlideContent(slide, staticSlide != null),
      ),
    );
  }

  Widget _buildSlideContent(SlideItem slide, bool isPinned) {
    if (slide.type == 'announcement') {
      return AnnouncementSlideView(slide: slide);
    }
    if (slide.type == 'birthday') {
      return BirthdaySlideView(slide: slide);
    }
    if (slide.type == 'upcoming') {
      return UpcomingSlideView(slide: slide);
    }
    if (slide.type == 'clock_weather') {
      return ClockWeatherSlideView(slide: slide);
    }
    if (slide.type == 'gallery') {
      return GallerySlideView(slide: slide);
    }
    return _ImageSlideView(slide: slide, isPinned: isPinned);
  }
}

class _ImageSlideView extends StatelessWidget {
  const _ImageSlideView({required this.slide, required this.isPinned});
  final SlideItem slide;
  final bool isPinned;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (slide.isVideo && slide.imageUrl.isNotEmpty)
          SlideVideoPlayerWidget(url: slide.imageUrl)
        else
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1200),
            child: TweenAnimationBuilder<double>(
              key: ValueKey(slide.imageUrl),
              tween: Tween(begin: 1.0, end: isPinned ? 1.0 : 1.08),
              duration: const Duration(seconds: 10),
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: slide.imageUrl.isNotEmpty
                  ? Image.network(slide.imageUrl, fit: BoxFit.cover)
                  : Container(color: Colors.black),
            ),
          ),
        // Scrim so captions stay legible over any photo or video
        if (slide.caption.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isLight
                    ? [Colors.transparent, Colors.white.withValues(alpha: 0.9)]
                    : [Colors.transparent, Colors.black87],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
        if (slide.caption.isNotEmpty)
          Positioned(
            left: 48,
            right: 48,
            bottom: 56,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              child: Text(
                slide.caption,
                key: ValueKey('${slide.caption}_${slide.id}'),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: isLight
                          ? AppColors.lightTextPrimary
                          : AppColors.textPrimary,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlaceholderBrand extends StatelessWidget {
  const _PlaceholderBrand();

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: isLight
              ? [const Color(0xFFFFFFFF), AppColors.lightBackground]
              : [const Color(0xFF1B1D26), AppColors.background],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded,
                color: AppColors.gold, size: 96),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Staff of the Month',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: isLight
                        ? AppColors.lightTextPrimary
                        : AppColors.textPrimary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
