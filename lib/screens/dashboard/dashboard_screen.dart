import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/employee.dart';
import '../../models/voting_period.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_container.dart';
import 'widgets/idle_slideshow.dart';
import 'widgets/live_podium.dart';
import 'widgets/winner_reveal.dart';

final slidesProvider = StreamProvider<List<SlideItem>>((ref) {
  return FirebaseFirestore.instance
      .collection('slideshow')
      .orderBy('order')
      .snapshots()
      .map((s) => s.docs
          .map((d) {
            final data = d.data();
            return SlideItem(
              id: d.id,
              type: data['type'] ?? 'image',
              imageUrl: data['imageUrl'] ?? '',
              caption: data['caption'] ?? '',
              enabled: data['enabled'] ?? true,
              isStatic: data['static'] ?? false,
              isVideo: data['isVideo'] ?? false,
              title: data['title'] ?? '',
              text: data['text'] ?? '',
              themeStyle: data['themeStyle'] ?? 'neon_orange',
              celebrationType: data['celebrationType'] ?? 'birthday',
              awardMonthYear: data['awardMonthYear'] ?? '',
              employeeName: data['employeeName'] ?? '',
              photoUrl: data['photoUrl'] ?? '',
              department: data['department'] ?? '',
              message: data['message'] ??
                  'Wishing you a fantastic birthday and another wonderful year!',
              layoutPreset: data['layoutPreset'] ?? 'dual_pane',
              effect: data['effect'] ?? 'confetti',
              eventDate: data['eventDate'] ?? '',
              eventTime: data['eventTime'] ?? '',
              eventLocation: data['eventLocation'] ?? '',
              eventCategory: data['eventCategory'] ?? 'presentation',
              weatherCity: data['weatherCity'] ?? 'OFFICE HQ',
              weatherTemp: data['weatherTemp'] ?? '24°C',
              weatherCondition: data['weatherCondition'] ?? 'Sunny',
              galleryUrls: (data['galleryUrls'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  const [],
              galleryCaptions: (data['galleryCaptions'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  const [],
              galleryIsVideo: (data['galleryIsVideo'] as List<dynamic>?)
                      ?.map((e) => e == true)
                      .toList() ??
                  const [],
            );
          })
          .toList());
});

final winnerProvider = StreamProvider.family<Employee?, String?>((ref, id) {
  if (id == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).watchEmployee(id);
});

final _dashboardSettingsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  return FirebaseFirestore.instance
      .collection('meta')
      .doc('settings')
      .snapshots()
      .map((s) => s.data() ?? {});
});

/// Meant to live full-screen in a kiosk browser on the office TV, pointed
/// at this route directly (see app.dart). Pure display — no auth, no
/// interaction, so anyone walking past can watch without touching it.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(currentPeriodProvider);
    final settings = ref.watch(_dashboardSettingsProvider).valueOrNull ?? {};
    final isLight = settings['slideshowTheme'] == 'light';
    final durationSeconds = (settings['slideshowDurationSeconds'] as num?)?.toInt() ?? 10;

    return Theme(
      data: isLight ? AppTheme.light : AppTheme.dark,
      child: Scaffold(
        backgroundColor:
            isLight ? AppColors.lightBackground : AppColors.background,
        body: period.when(
          loading: () => const _Loading(),
          error: (e, st) => const _Loading(),
          data: (p) {
            if (p == null ||
                p.status == VotingStatus.upcoming ||
                p.status == VotingStatus.closed) {
              final slides = ref.watch(slidesProvider);
              return slides.when(
                data: (s) => IdleSlideshow(
                  slides: s,
                  durationSeconds: durationSeconds,
                ),
                loading: () => IdleSlideshow(
                  slides: const [],
                  durationSeconds: durationSeconds,
                ),
                error: (e, st) => IdleSlideshow(
                  slides: const [],
                  durationSeconds: durationSeconds,
                ),
              );
            }

            if (p.status == VotingStatus.reveal) {
              final winner = ref.watch(winnerProvider(p.winnerId));
              return winner.when(
                data: (w) => WinnerReveal(
                  winner: w,
                  videoUrl: p.celebrationVideoUrl,
                  message: p.celebrationMessage,
                ),
                loading: () => const _Loading(),
                error: (e, st) => const _Loading(),
              );
            }

            // active
            return _LiveDashboard(period: p);
          },
        ),
      ),
    );
  }
}

class _LiveDashboard extends ConsumerWidget {
  const _LiveDashboard({required this.period});
  final VotingPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tally = ref.watch(liveTallyProvider);
    final totalVotes =
        tally.valueOrNull?.fold<int>(0, (acc, r) => acc + r.votes) ?? 0;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Staff of the Month — Live Voting',
                    style: Theme.of(context).textTheme.displayMedium),
                GlassContainer(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  borderRadius: AppRadius.pill,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LivePulse(),
                      const SizedBox(width: 8),
                      Text('$totalVotes votes cast',
                          style: Theme.of(context).textTheme.labelLarge),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: tally.when(
                loading: () => const _Loading(),
                error: (e, st) => const _Loading(),
                data: (results) => results.isEmpty
                    ? Center(
                        child: Text('Waiting for the first vote…',
                            style: Theme.of(context).textTheme.headlineMedium),
                      )
                    : LivePodium(results: results),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LivePulse extends StatefulWidget {
  @override
  State<_LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<_LivePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_c),
      child: const CircleDot(),
    );
  }
}

class CircleDot extends StatelessWidget {
  const CircleDot({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: AppColors.liveGreen,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) {
    return const Center(
        child: CircularProgressIndicator(color: AppColors.gold));
  }
}
