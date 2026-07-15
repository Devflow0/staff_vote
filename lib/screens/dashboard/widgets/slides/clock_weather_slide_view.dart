import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../idle_slideshow.dart';

/// Full-screen Apple iOS StandBy inspired Clock & Weather Slide.
/// Features live digital time/date on one card and detailed weather showcase on the other.
/// Adapts cleanly to Light and Dark StandBy themes.
class ClockWeatherSlideView extends StatefulWidget {
  const ClockWeatherSlideView({super.key, required this.slide});

  final SlideItem slide;

  @override
  State<ClockWeatherSlideView> createState() => _ClockWeatherSlideViewState();
}

class _ClockWeatherSlideViewState extends State<ClockWeatherSlideView> {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final timeStr = DateFormat('h:mm').format(_now);
    final amPmStr = DateFormat('a').format(_now);
    final dateStr = DateFormat('EEEE, MMMM d').format(_now);

    // Pick weather icon & gradient color
    IconData weatherIcon;
    Color weatherColor;
    String condition = widget.slide.weatherCondition;
    if (condition.isEmpty) condition = 'Sunny';

    switch (condition.toLowerCase()) {
      case 'rainy':
      case 'rain':
        weatherIcon = Icons.water_drop_rounded;
        weatherColor = const Color(0xFF007AFF);
        break;
      case 'cloudy':
      case 'cloud':
        weatherIcon = Icons.cloud_rounded;
        weatherColor = const Color(0xFF8E8E93);
        break;
      case 'snowy':
      case 'snow':
        weatherIcon = Icons.ac_unit_rounded;
        weatherColor = const Color(0xFF5AC8FA);
        break;
      case 'sunny':
      default:
        weatherIcon = Icons.wb_sunny_rounded;
        weatherColor = const Color(0xFFFF9500);
        break;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.3,
          colors: isLight
              ? [const Color(0xFFF2F6FC), const Color(0xFFE2E8F0)]
              : [const Color(0xFF0A101D), const Color(0xFF030509)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 70),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            children: [
              // ── LEFT PANE: STANDBY CLOCK CARD ─────────────────────────────
              Expanded(
                flex: 11,
                child: Container(
                  padding: const EdgeInsets.all(56),
                  decoration: BoxDecoration(
                    color: isLight
                        ? Colors.white.withValues(alpha: 0.88)
                        : const Color(0xFF141622).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(
                      color: isLight
                          ? const Color(0xFFFF9500).withValues(alpha: 0.6)
                          : const Color(0xFFFF9500).withValues(alpha: 0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9500)
                            .withValues(alpha: isLight ? 0.15 : 0.25),
                        blurRadius: 50,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9500)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.access_time_rounded,
                                    color: Color(0xFFFF9500), size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'STANDBY CLOCK',
                                  style: TextStyle(
                                    color: Color(0xFFFF9500),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            timeStr,
                            style: TextStyle(
                              color: isLight
                                  ? const Color(0xFF1D1D1F)
                                  : const Color(0xFFFF9500),
                              fontSize: 110,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -4.0,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            amPmStr,
                            style: TextStyle(
                              color: isLight ? Colors.black54 : Colors.white70,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        dateStr.toUpperCase(),
                        style: TextStyle(
                          color: isLight ? Colors.black87 : Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 40),

              // ── RIGHT PANE: STANDBY WEATHER CARD ──────────────────────────
              Expanded(
                flex: 10,
                child: Container(
                  padding: const EdgeInsets.all(56),
                  decoration: BoxDecoration(
                    color: isLight
                        ? Colors.white.withValues(alpha: 0.88)
                        : const Color(0xFF141622).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(
                      color: weatherColor.withValues(alpha: isLight ? 0.6 : 0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: weatherColor
                            .withValues(alpha: isLight ? 0.15 : 0.25),
                        blurRadius: 50,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: weatherColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_on_rounded,
                                    color: weatherColor, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  widget.slide.weatherCity.isNotEmpty
                                      ? widget.slide.weatherCity.toUpperCase()
                                      : 'OFFICE HQ',
                                  style: TextStyle(
                                    color: weatherColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(weatherIcon, color: weatherColor, size: 56),
                        ],
                      ),
                      const SizedBox(height: 36),
                      Text(
                        widget.slide.weatherTemp.isNotEmpty
                            ? widget.slide.weatherTemp
                            : '24°C',
                        style: TextStyle(
                          color: isLight ? const Color(0xFF1D1D1F) : Colors.white,
                          fontSize: 96,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -3.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        condition,
                        style: TextStyle(
                          color: weatherColor,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isLight
                              ? Colors.grey.shade100
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _WeatherStat(
                                isLight: isLight,
                                label: 'HUMIDITY',
                                value: '62%'),
                            Container(
                                width: 1,
                                height: 36,
                                color: isLight ? Colors.black12 : Colors.white12),
                            _WeatherStat(
                                isLight: isLight,
                                label: 'WIND',
                                value: '14 km/h'),
                            Container(
                                width: 1,
                                height: 36,
                                color: isLight ? Colors.black12 : Colors.white12),
                            _WeatherStat(
                                isLight: isLight, label: 'AIR QUALITY', value: 'AQI 32'),
                          ],
                        ),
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

class _WeatherStat extends StatelessWidget {
  const _WeatherStat({
    required this.isLight,
    required this.label,
    required this.value,
  });
  final bool isLight;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
              color: isLight ? Colors.black54 : Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
              color: isLight ? Colors.black87 : Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
