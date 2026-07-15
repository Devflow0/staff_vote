import 'dart:ui';
import 'package:flutter/material.dart';
import '../idle_slideshow.dart';

/// Full-screen Apple iOS StandBy inspired Announcement Slide for the TV slideshow.
/// Automatically adapts to Light and Dark themes.
class AnnouncementSlideView extends StatelessWidget {
  const AnnouncementSlideView({super.key, required this.slide});

  final SlideItem slide;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    // Pick gradient and accent colors based on themeStyle and themeMode
    List<Color> gradientColors;
    Color accentColor;
    IconData headerIcon;

    switch (slide.themeStyle) {
      case 'neon_blue':
        gradientColors = isLight
            ? const [Color(0xFFE5F0FF), Color(0xFFF2F4F8)]
            : const [Color(0xFF001F4D), Color(0xFF050811)];
        accentColor = const Color(0xFF007AFF);
        headerIcon = Icons.notifications_active_rounded;
        break;
      case 'neon_purple':
        gradientColors = isLight
            ? const [Color(0xFFF5EAFF), Color(0xFFF2F4F8)]
            : const [Color(0xFF26004D), Color(0xFF050811)];
        accentColor = const Color(0xFFBF5AF2);
        headerIcon = Icons.auto_awesome_rounded;
        break;
      case 'gold_luxury':
        gradientColors = isLight
            ? const [Color(0xFFFFFBEA), Color(0xFFF2F4F8)]
            : const [Color(0xFF332200), Color(0xFF0A0805)];
        accentColor = const Color(0xFFE5A100);
        headerIcon = Icons.star_rounded;
        break;
      case 'dark_glass':
        gradientColors = isLight
            ? const [Color(0xFFEBF8EE), Color(0xFFF2F4F8)]
            : const [Color(0xFF1C1C1E), Color(0xFF000000)];
        accentColor = const Color(0xFF30D158);
        headerIcon = Icons.layers_rounded;
        break;
      case 'neon_orange':
      default:
        gradientColors = isLight
            ? const [Color(0xFFFFF2E5), Color(0xFFF2F4F8)]
            : const [Color(0xFF4A1E00), Color(0xFF050811)];
        accentColor = const Color(0xFFFF9500);
        headerIcon = Icons.campaign_rounded;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.3,
          colors: gradientColors,
        ),
      ),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 80, vertical: 60),
          constraints: const BoxConstraints(maxWidth: 1100),
          decoration: BoxDecoration(
            color: isLight
                ? Colors.white.withValues(alpha: 0.88)
                : const Color(0xFF14161F).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(44),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: isLight ? 0.15 : 0.25),
                blurRadius: 60,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: isLight ? 0.08 : 0.6),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(44),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Padding(
                padding: const EdgeInsets.all(56.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: accentColor),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.3),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Icon(headerIcon, color: accentColor, size: 40),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: accentColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'OFFICE STANDBY ANNOUNCEMENT',
                                    style: TextStyle(
                                      color: accentColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 3,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                slide.title.isNotEmpty
                                    ? slide.title
                                    : 'Team Notice',
                                style: TextStyle(
                                  color: isLight
                                      ? Colors.black87
                                      : Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: isLight
                            ? Colors.grey.shade100.withValues(alpha: 0.8)
                            : Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: isLight
                              ? Colors.black.withValues(alpha: 0.05)
                              : Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        slide.text,
                        style: TextStyle(
                          color: isLight
                              ? const Color(0xFF1D1D1F)
                              : Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
