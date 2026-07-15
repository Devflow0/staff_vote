import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../idle_slideshow.dart';
import 'gallery_slide_view.dart';

/// Full-screen Apple iOS StandBy inspired Birthday Slide for the TV slideshow.
/// Supports multiple preset layouts (`dual_pane`, `top_down`, `split_card`, `hero_center`)
/// and celebration effects (`confetti`, `balloons`, `sparkles`, `none`).
/// Automatically adapts to Light and Dark Apple StandBy themes.
class BirthdaySlideView extends StatefulWidget {
  const BirthdaySlideView({super.key, required this.slide});

  final SlideItem slide;

  @override
  State<BirthdaySlideView> createState() => _BirthdaySlideViewState();
}

class _BirthdaySlideViewState extends State<BirthdaySlideView>
    with TickerProviderStateMixin {
  late AnimationController _effectController;

  @override
  void initState() {
    super.initState();
    _effectController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _effectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Rich celebratory background adapting to Light / Dark mode
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 1.4,
              colors: isLight
                  ? const [
                      Color(0xFFFFF7DB), // warm celebration gold/light
                      Color(0xFFF4EBFD),
                      Color(0xFFEAEFF8),
                    ]
                  : const [
                      Color(0xFF3B1E54), // deep celebratory purple/gold
                      Color(0xFF140C24),
                      Color(0xFF07050E),
                    ],
            ),
          ),
        ),

        // Layout Preset Content
        _buildLayoutPreset(widget.slide, isLight),

        // Celebration Effects Overlay
        if (widget.slide.effect == 'confetti')
          _ConfettiOverlay(controller: _effectController)
        else if (widget.slide.effect == 'balloons')
          _BalloonsOverlay(controller: _effectController)
        else if (widget.slide.effect == 'sparkles')
          _SparklesOverlay(controller: _effectController),
      ],
    );
  }

  Widget _buildLayoutPreset(SlideItem slide, bool isLight) {
    switch (slide.layoutPreset) {
      case 'top_down':
        return _TopDownLayout(slide: slide, isLight: isLight);
      case 'split_card':
        return _SplitCardLayout(slide: slide, isLight: isLight);
      case 'hero_center':
        return _HeroCenterLayout(slide: slide, isLight: isLight);
      case 'dual_pane':
      default:
        return _DualPaneLayout(slide: slide, isLight: isLight);
    }
  }
}

// ── PRESET 1: DUAL PANE LAYOUT ──────────────────────────────────────────────
class _DualPaneLayout extends StatelessWidget {
  const _DualPaneLayout({required this.slide, required this.isLight});
  final SlideItem slide;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 60),
      child: Row(
        children: [
          // Left Pane: Photo Avatar Card
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: isLight
                    ? Colors.white.withValues(alpha: 0.85)
                    : const Color(0xFF1F1535).withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: isLight
                      ? const Color(0xFFE5A100).withValues(alpha: 0.6)
                      : const Color(0xFFFFD60A).withValues(alpha: 0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD60A)
                        .withValues(alpha: isLight ? 0.2 : 0.15),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Padding(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isLight
                                  ? const Color(0xFFE5A100)
                                  : const Color(0xFFFFD60A),
                              width: 5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFD60A)
                                    .withValues(alpha: 0.35),
                                blurRadius: 30,
                              ),
                            ],
                            image: (slide.photoUrl.isNotEmpty && !slide.isVideo)
                                ? DecorationImage(
                                    image: NetworkImage(slide.photoUrl),
                                    fit: BoxFit.cover)
                                : null,
                            color: isLight
                                ? const Color(0xFFF3E8FF)
                                : const Color(0xFF38235C),
                          ),
                          child: ClipOval(
                            child: slide.photoUrl.isEmpty
                                ? Icon(
                                    slide.celebrationType == 'staff_of_month'
                                        ? Icons.emoji_events_rounded
                                        : Icons.cake_rounded,
                                    size: 110,
                                    color: isLight
                                        ? const Color(0xFFE5A100)
                                        : const Color(0xFFFFD60A))
                                : slide.isVideo
                                    ? SlideVideoPlayerWidget(url: slide.photoUrl)
                                    : null,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          slide.employeeName.isNotEmpty
                              ? slide.employeeName
                              : (slide.celebrationType == 'staff_of_month'
                                  ? 'Featured Star'
                                  : 'Birthday Star'),
                          style: TextStyle(
                            color: isLight
                                ? const Color(0xFF1D1D1F)
                                : Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (slide.department.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            slide.department,
                            style: TextStyle(
                              color: isLight
                                  ? const Color(0xFFD97706)
                                  : const Color(0xFFFFD60A),
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 48),

          // Right Pane: Celebration Banner & Wish Message
          Expanded(
            flex: 6,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD60A)
                        .withValues(alpha: isLight ? 0.3 : 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isLight
                          ? const Color(0xFFD97706)
                          : const Color(0xFFFFD60A),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          slide.celebrationType == 'staff_of_month'
                              ? Icons.emoji_events_rounded
                              : Icons.auto_awesome_rounded,
                          color: isLight
                              ? const Color(0xFFD97706)
                              : const Color(0xFFFFD60A),
                          size: 28),
                      const SizedBox(width: 12),
                      Text(
                        slide.celebrationType == 'staff_of_month'
                            ? (slide.awardMonthYear.isNotEmpty
                                ? 'STAFF OF THE MONTH • ${slide.awardMonthYear.toUpperCase()}'
                                : 'STAFF OF THE MONTH CELEBRATION')
                            : 'HAPPY BIRTHDAY CELEBRATION',
                        style: TextStyle(
                          color: isLight
                              ? const Color(0xFFD97706)
                              : const Color(0xFFFFD60A),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  slide.celebrationType == 'staff_of_month'
                      ? '🏆 Celebrating Excellence\n& Outstanding Dedication!'
                      : '🎉 Wishing You\nAn Amazing Day!',
                  style: TextStyle(
                    color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: isLight
                        ? Colors.white.withValues(alpha: 0.8)
                        : Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isLight
                          ? Colors.black.withValues(alpha: 0.08)
                          : Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Text(
                    slide.message.isNotEmpty
                        ? slide.message
                        : (slide.celebrationType == 'staff_of_month'
                            ? 'Congratulations on being named Staff of the Month! Thank you for your incredible dedication and hard work!'
                            : 'Wishing you a fantastic birthday and another wonderful year filled with happiness and success!'),
                    style: TextStyle(
                      color: isLight ? const Color(0xFF2D2D2F) : Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── PRESET 2: TOP DOWN LAYOUT ───────────────────────────────────────────────
class _TopDownLayout extends StatelessWidget {
  const _TopDownLayout({required this.slide, required this.isLight});
  final SlideItem slide;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 100, vertical: 50),
        padding: const EdgeInsets.all(50),
        decoration: BoxDecoration(
          color: isLight
              ? Colors.white.withValues(alpha: 0.88)
              : const Color(0xFF1D1433).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(44),
          border: Border.all(
            color: isLight
                ? const Color(0xFFE5A100).withValues(alpha: 0.6)
                : const Color(0xFFFFD60A).withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD60A)
                  .withValues(alpha: isLight ? 0.15 : 0.2),
              blurRadius: 50,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                    slide.celebrationType == 'staff_of_month'
                        ? Icons.emoji_events_rounded
                        : Icons.cake_rounded,
                    color: isLight
                        ? const Color(0xFFD97706)
                        : const Color(0xFFFFD60A),
                    size: 36),
                const SizedBox(width: 14),
                Text(
                  slide.celebrationType == 'staff_of_month'
                      ? (slide.awardMonthYear.isNotEmpty
                          ? 'OFFICE STAFF OF THE MONTH • ${slide.awardMonthYear.toUpperCase()}'
                          : 'OFFICE STAFF OF THE MONTH')
                      : 'OFFICE BIRTHDAY CELEBRATION',
                  style: TextStyle(
                    color: isLight
                        ? const Color(0xFFD97706)
                        : const Color(0xFFFFD60A),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36),
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isLight
                      ? const Color(0xFFE5A100)
                      : const Color(0xFFFFD60A),
                  width: 4,
                ),
                image: (slide.photoUrl.isNotEmpty && !slide.isVideo)
                    ? DecorationImage(
                        image: NetworkImage(slide.photoUrl), fit: BoxFit.cover)
                    : null,
                color: isLight
                    ? const Color(0xFFF3E8FF)
                    : const Color(0xFF38235C),
              ),
              child: ClipOval(
                child: slide.photoUrl.isEmpty
                    ? Icon(
                        slide.celebrationType == 'staff_of_month'
                            ? Icons.emoji_events_rounded
                            : Icons.person,
                        size: 90,
                        color: isLight
                            ? const Color(0xFFE5A100)
                            : const Color(0xFFFFD60A))
                    : slide.isVideo
                        ? SlideVideoPlayerWidget(url: slide.photoUrl)
                        : null,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              slide.employeeName.isNotEmpty
                  ? slide.employeeName
                  : (slide.celebrationType == 'staff_of_month'
                      ? 'Featured Star'
                      : 'Birthday Star'),
              style: TextStyle(
                color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (slide.department.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                slide.department,
                style: TextStyle(
                  color: isLight
                      ? const Color(0xFFD97706)
                      : const Color(0xFFFFD60A),
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 32),
            Container(
              constraints: const BoxConstraints(maxWidth: 800),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isLight
                    ? Colors.grey.shade100.withValues(alpha: 0.8)
                    : Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                slide.message.isNotEmpty
                    ? slide.message
                    : (slide.celebrationType == 'staff_of_month'
                        ? 'Congratulations on being selected as Staff of the Month! Thank you for your outstanding contributions!'
                        : 'Wishing you all the joy and happiness on your special day!'),
                style: TextStyle(
                  color: isLight ? const Color(0xFF2D2D2F) : Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── PRESET 3: SPLIT CARD LAYOUT ─────────────────────────────────────────────
class _SplitCardLayout extends StatelessWidget {
  const _SplitCardLayout({required this.slide, required this.isLight});
  final SlideItem slide;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 80),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(48),
          color: isLight ? Colors.white : const Color(0xFF161026),
          border: Border.all(
            color: isLight
                ? const Color(0xFFE5A100)
                : const Color(0xFFFFD60A),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isLight ? 0.08 : 0.3),
              blurRadius: 40,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(46),
          child: Row(
            children: [
              // Photo Half
              Expanded(
                flex: 5,
                child: Container(
                  decoration: BoxDecoration(
                    color: isLight
                        ? const Color(0xFFF5EAFF)
                        : const Color(0xFF2E1C4A),
                    image: (slide.photoUrl.isNotEmpty && !slide.isVideo)
                        ? DecorationImage(
                            image: NetworkImage(slide.photoUrl),
                            fit: BoxFit.cover)
                        : null,
                  ),
                  child: slide.photoUrl.isEmpty
                      ? Center(
                          child: Icon(
                              slide.celebrationType == 'staff_of_month'
                                  ? Icons.emoji_events_rounded
                                  : Icons.cake_rounded,
                              size: 140,
                              color: isLight
                                  ? const Color(0xFFE5A100)
                                  : const Color(0xFFFFD60A)))
                      : slide.isVideo
                          ? SlideVideoPlayerWidget(url: slide.photoUrl)
                          : null,
                ),
              ),
              // Message Half
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(50),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slide.celebrationType == 'staff_of_month'
                            ? (slide.awardMonthYear.isNotEmpty
                                ? 'STAFF OF THE MONTH • ${slide.awardMonthYear.toUpperCase()}!'
                                : 'STAFF OF THE MONTH!')
                            : 'HAPPY BIRTHDAY!',
                        style: TextStyle(
                            color: isLight
                                ? const Color(0xFFD97706)
                                : const Color(0xFFFFD60A),
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        slide.employeeName.isNotEmpty
                            ? slide.employeeName
                            : (slide.celebrationType == 'staff_of_month'
                                ? 'Featured Star'
                                : 'Colleague'),
                        style: TextStyle(
                            color: isLight
                                ? const Color(0xFF1D1D1F)
                                : Colors.white,
                            fontSize: 46,
                            fontWeight: FontWeight.bold),
                      ),
                      if (slide.department.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(slide.department,
                            style: TextStyle(
                                color: isLight
                                    ? Colors.black54
                                    : Colors.white70,
                                fontSize: 22)),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        slide.message.isNotEmpty
                            ? slide.message
                            : (slide.celebrationType == 'staff_of_month'
                                ? 'In recognition of your exceptional dedication, positive attitude, and outstanding achievements!'
                                : 'May your birthday be filled with celebration, laughter, and wonderful memories!'),
                        style: TextStyle(
                            color: isLight
                                ? const Color(0xFF2D2D2F)
                                : Colors.white,
                            fontSize: 26,
                            height: 1.4,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── PRESET 4: HERO CENTER LAYOUT ────────────────────────────────────────────
class _HeroCenterLayout extends StatelessWidget {
  const _HeroCenterLayout({required this.slide, required this.isLight});
  final SlideItem slide;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(60),
        constraints: const BoxConstraints(maxWidth: 950),
        padding: const EdgeInsets.all(60),
        decoration: BoxDecoration(
          gradient: isLight
              ? const LinearGradient(
                  colors: [Color(0xFFFFFBEA), Color(0xFFFFFFFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Color(0xFF331C5C), Color(0xFF160A2A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          borderRadius: BorderRadius.circular(52),
          border: Border.all(
            color: isLight ? const Color(0xFFE5A100) : const Color(0xFFFFD60A),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFFFFD60A)
                    .withValues(alpha: isLight ? 0.15 : 0.3),
                blurRadius: 60),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: isLight
                        ? const Color(0xFFE5A100)
                        : const Color(0xFFFFD60A),
                    width: 4),
                image: (slide.photoUrl.isNotEmpty && !slide.isVideo)
                    ? DecorationImage(
                        image: NetworkImage(slide.photoUrl), fit: BoxFit.cover)
                    : null,
                color: isLight
                    ? const Color(0xFFF3E8FF)
                    : const Color(0xFF432B70),
              ),
              child: ClipOval(
                child: slide.photoUrl.isEmpty
                    ? Icon(
                        slide.celebrationType == 'staff_of_month'
                            ? Icons.emoji_events_rounded
                            : Icons.cake_rounded,
                        size: 80,
                        color: isLight
                            ? const Color(0xFFE5A100)
                            : const Color(0xFFFFD60A))
                    : slide.isVideo
                        ? SlideVideoPlayerWidget(url: slide.photoUrl)
                        : null,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              slide.celebrationType == 'staff_of_month'
                  ? (slide.awardMonthYear.isNotEmpty
                      ? '🏆 STAFF OF THE MONTH (${slide.awardMonthYear.toUpperCase()}) 🏆'
                      : '🏆 STAFF OF THE MONTH 🏆')
                  : '🎂 HAPPY BIRTHDAY! 🎂',
              style: TextStyle(
                  color: isLight
                      ? const Color(0xFFD97706)
                      : const Color(0xFFFFD60A),
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4),
            ),
            const SizedBox(height: 12),
            Text(
              slide.employeeName.isNotEmpty
                  ? slide.employeeName
                  : (slide.celebrationType == 'staff_of_month'
                      ? 'Featured Star'
                      : 'Birthday VIP'),
              style: TextStyle(
                  color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                  fontSize: 54,
                  fontWeight: FontWeight.w900),
            ),
            if (slide.department.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(slide.department,
                  style: TextStyle(
                      color: isLight ? Colors.black54 : Colors.white70,
                      fontSize: 24)),
            ],
            const SizedBox(height: 36),
            Text(
              slide.message.isNotEmpty
                  ? slide.message
                  : (slide.celebrationType == 'staff_of_month'
                      ? 'Honoring your dedication, leadership, and exceptional commitment to our team this month!'
                      : 'We hope your special day brings you all that your heart desires!'),
              style: TextStyle(
                  color: isLight ? const Color(0xFF2D2D2F) : Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  height: 1.35),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── CELEBRATION EFFECT OVERLAYS ─────────────────────────────────────────────

class _ConfettiOverlay extends StatelessWidget {
  const _ConfettiOverlay({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(progress: controller.value),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});
  final double progress;

  static final List<Color> _colors = [
    const Color(0xFFFFD60A),
    const Color(0xFFFF3B30),
    const Color(0xFF34C759),
    const Color(0xFF007AFF),
    const Color(0xFFBF5AF2),
    const Color(0xFFFF9500),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 60; i++) {
      final startX = rand.nextDouble() * size.width;
      final speed = 0.5 + rand.nextDouble() * 0.8;
      final yOffset = ((progress * speed + rand.nextDouble()) % 1.0) * (size.height + 100) - 50;
      final sway = sin((progress * 4 + rand.nextDouble() * 10) * pi) * 25;
      final x = startX + sway;
      final sizePx = 8.0 + rand.nextDouble() * 10.0;

      paint.color = _colors[i % _colors.length];
      canvas.save();
      canvas.translate(x, yOffset);
      canvas.rotate((progress * 6 + rand.nextDouble() * 10) * pi);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: sizePx, height: sizePx * 0.6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _BalloonsOverlay extends StatelessWidget {
  const _BalloonsOverlay({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => CustomPaint(
          painter: _BalloonsPainter(progress: controller.value),
        ),
      ),
    );
  }
}

class _BalloonsPainter extends CustomPainter {
  _BalloonsPainter({required this.progress});
  final double progress;

  static final List<Color> _colors = [
    const Color(0xFFFF3B30).withValues(alpha: 0.85),
    const Color(0xFF007AFF).withValues(alpha: 0.85),
    const Color(0xFFFF9500).withValues(alpha: 0.85),
    const Color(0xFFBF5AF2).withValues(alpha: 0.85),
    const Color(0xFF34C759).withValues(alpha: 0.85),
    const Color(0xFFFFD60A).withValues(alpha: 0.85),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(99);
    final paint = Paint()..style = PaintingStyle.fill;
    final stringPaint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (int i = 0; i < 15; i++) {
      final startX = rand.nextDouble() * size.width;
      final speed = 0.3 + rand.nextDouble() * 0.5;
      final yOffset = size.height + 100 - (((progress * speed + rand.nextDouble()) % 1.0) * (size.height + 250));
      final sway = cos((progress * 3 + rand.nextDouble() * 10) * pi) * 20;
      final x = startX + sway;
      final radius = 24.0 + rand.nextDouble() * 16.0;

      canvas.drawLine(Offset(x, yOffset + radius), Offset(x + sway * 0.3, yOffset + radius + 50), stringPaint);

      paint.color = _colors[i % _colors.length];
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, yOffset), width: radius * 1.6, height: radius * 2.0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BalloonsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SparklesOverlay extends StatelessWidget {
  const _SparklesOverlay({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => CustomPaint(
          painter: _SparklesPainter(progress: controller.value),
        ),
      ),
    );
  }
}

class _SparklesPainter extends CustomPainter {
  _SparklesPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(777);
    final paint = Paint()..color = const Color(0xFFFFD60A);

    for (int i = 0; i < 40; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final phase = (progress * 5 + rand.nextDouble() * 10) % 2.0;
      final scale = phase < 1.0 ? phase : (2.0 - phase);
      final radius = 2.0 + scale * 6.0;

      paint.color = const Color(0xFFFFD60A).withValues(alpha: scale.clamp(0.2, 1.0));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
