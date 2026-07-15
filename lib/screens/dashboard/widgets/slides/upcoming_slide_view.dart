import 'dart:ui';
import 'package:flutter/material.dart';
import '../idle_slideshow.dart';

/// Full-screen Apple iOS StandBy inspired Upcoming Events Slide.
/// Displays upcoming events, presentations, trainings, dates, times, and locations.
/// Automatically adapts to Light and Dark Apple StandBy themes.
class UpcomingSlideView extends StatelessWidget {
  const UpcomingSlideView({super.key, required this.slide});

  final SlideItem slide;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    // Pick badge color and icon based on category
    Color badgeColor;
    IconData categoryIcon;
    String categoryName = slide.eventCategory.toUpperCase();

    switch (slide.eventCategory.toLowerCase()) {
      case 'training':
        badgeColor = const Color(0xFF5856D6); // Apple Purple
        categoryIcon = Icons.school_rounded;
        if (categoryName.isEmpty) categoryName = 'TRAINING SESSION';
        break;
      case 'meeting':
        badgeColor = const Color(0xFF007AFF); // Apple Blue
        categoryIcon = Icons.groups_rounded;
        if (categoryName.isEmpty) categoryName = 'TEAM MEETING';
        break;
      case 'party':
      case 'celebration':
        badgeColor = const Color(0xFFFF2D55); // Apple Pink
        categoryIcon = Icons.celebration_rounded;
        if (categoryName.isEmpty) categoryName = 'OFFICE CELEBRATION';
        break;
      case 'presentation':
      default:
        badgeColor = const Color(0xFFFF9500); // Apple Orange
        categoryIcon = Icons.slideshow_rounded;
        if (categoryName.isEmpty) categoryName = 'PRESENTATION & TALK';
        break;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 1.4,
          colors: isLight
              ? [
                  badgeColor.withValues(alpha: 0.15),
                  const Color(0xFFF2F4F8),
                  const Color(0xFFE5E9F0),
                ]
              : [
                  badgeColor.withValues(alpha: 0.35),
                  const Color(0xFF10121C),
                  const Color(0xFF05070E),
                ],
        ),
      ),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 100, vertical: 70),
          constraints: const BoxConstraints(maxWidth: 1100),
          decoration: BoxDecoration(
            color: isLight
                ? Colors.white.withValues(alpha: 0.88)
                : const Color(0xFF161824).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(48),
            border: Border.all(
              color: badgeColor.withValues(alpha: isLight ? 0.6 : 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: badgeColor.withValues(alpha: isLight ? 0.15 : 0.25),
                blurRadius: 60,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(48),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Padding(
                padding: const EdgeInsets.all(60.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Category Tag & StandBy Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: badgeColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(categoryIcon, color: badgeColor, size: 24),
                              const SizedBox(width: 10),
                              Text(
                                categoryName,
                                style: TextStyle(
                                  color: badgeColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isLight
                                ? Colors.grey.shade200
                                : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event_available_rounded,
                                  size: 18,
                                  color: isLight
                                      ? Colors.black54
                                      : Colors.white70),
                              const SizedBox(width: 8),
                              Text(
                                'UPCOMING EVENT',
                                style: TextStyle(
                                  color: isLight
                                      ? Colors.black54
                                      : Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Event Title
                    Text(
                      slide.title.isNotEmpty
                          ? slide.title
                          : 'Quarterly Town Hall & Product Roadmap',
                      style: TextStyle(
                        color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.0,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Date, Time, and Location Pills
                    Row(
                      children: [
                        // Date Pill
                        Expanded(
                          child: _EventInfoCard(
                            isLight: isLight,
                            icon: Icons.calendar_today_rounded,
                            iconColor: const Color(0xFF34C759),
                            label: 'DATE',
                            value: slide.eventDate.isNotEmpty
                                ? slide.eventDate
                                : 'Friday, Aug 15',
                          ),
                        ),
                        const SizedBox(width: 24),

                        // Time Pill
                        Expanded(
                          child: _EventInfoCard(
                            isLight: isLight,
                            icon: Icons.access_time_filled_rounded,
                            iconColor: const Color(0xFF007AFF),
                            label: 'TIME',
                            value: slide.eventTime.isNotEmpty
                                ? slide.eventTime
                                : '2:00 PM - 3:30 PM',
                          ),
                        ),
                        const SizedBox(width: 24),

                        // Location Pill
                        Expanded(
                          child: _EventInfoCard(
                            isLight: isLight,
                            icon: Icons.location_on_rounded,
                            iconColor: const Color(0xFFFF2D55),
                            label: 'LOCATION',
                            value: slide.eventLocation.isNotEmpty
                                ? slide.eventLocation
                                : 'Main Conference Hall A',
                          ),
                        ),
                      ],
                    ),
                    if (slide.text.isNotEmpty) ...[
                      const SizedBox(height: 36),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: isLight
                              ? Colors.grey.shade100.withValues(alpha: 0.8)
                              : Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(24),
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
                                ? const Color(0xFF2D2D2F)
                                : Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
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
    );
  }
}

class _EventInfoCard extends StatelessWidget {
  const _EventInfoCard({
    required this.isLight,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final bool isLight;
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isLight
            ? Colors.grey.shade100
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isLight
              ? Colors.black.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isLight ? Colors.black54 : Colors.white60,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
