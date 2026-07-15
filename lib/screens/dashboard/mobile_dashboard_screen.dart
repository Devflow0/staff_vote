import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/employee.dart';
import '../../models/voting_period.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import 'dashboard_screen.dart';
import 'widgets/idle_slideshow.dart';

class MobileDashboardScreen extends ConsumerStatefulWidget {
  const MobileDashboardScreen({
    super.key,
    required this.onNavigateToVote,
  });

  final VoidCallback onNavigateToVote;

  @override
  ConsumerState<MobileDashboardScreen> createState() =>
      _MobileDashboardScreenState();
}

class _MobileDashboardScreenState extends ConsumerState<MobileDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final employee = ref.watch(currentEmployeeProvider).valueOrNull;
    final period = ref.watch(currentPeriodProvider);
    final slides = ref.watch(slidesProvider).valueOrNull ?? [];

    return Scaffold(
      backgroundColor:
          isLight ? const Color(0xFFF2F2F7) : const Color(0xFF000000),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverSafeArea(
            bottom: false,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. WELCOME HEADER & WEATHER/CLOCK CAPSULE
                    _buildWelcomeHeader(employee, isLight, slides),
                    const SizedBox(height: 20),

                    // 2. HERO CENTERPIECE: VOTING STATUS & ACTION CARD
                    _buildHeroVotingCard(period, isLight),
                    const SizedBox(height: 24),

                    // 3. MODULAR OFFICE HIGHLIGHTS & WIDGETS
                    _buildOfficeHighlights(slides, isLight),
                    const SizedBox(height: 110), // clear floating bottom bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(
      Employee? employee, bool isLight, List<SlideItem> slides) {
    final firstName = employee?.name.split(' ').first ?? 'Teammate';
    final dept = employee?.department ?? '';

    // Find clock_weather slide if available
    final weatherSlide = slides.cast<SlideItem?>().firstWhere(
          (s) => s?.type == 'clock_weather' && (s?.enabled ?? false),
          orElse: () => null,
        );

    final city = weatherSlide?.weatherCity.isNotEmpty == true
        ? weatherSlide!.weatherCity
        : 'OFFICE HQ';
    final temp = weatherSlide?.weatherTemp.isNotEmpty == true
        ? weatherSlide!.weatherTemp
        : '24°C';
    final cond = weatherSlide?.weatherCondition.isNotEmpty == true
        ? weatherSlide!.weatherCondition
        : 'Sunny';

    IconData weatherIcon = Icons.wb_sunny_rounded;
    Color weatherColor = const Color(0xFFFFD60A);
    if (cond.toLowerCase().contains('cloud')) {
      weatherIcon = Icons.cloud_rounded;
      weatherColor = Colors.blueGrey;
    } else if (cond.toLowerCase().contains('rain')) {
      weatherIcon = Icons.water_drop_rounded;
      weatherColor = Colors.blueAccent;
    } else if (cond.toLowerCase().contains('snow')) {
      weatherIcon = Icons.ac_unit_rounded;
      weatherColor = Colors.lightBlueAccent;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMMM d').format(DateTime.now()),
                    style: TextStyle(
                      color: isLight
                          ? Colors.black.withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.5),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Hello, $firstName',
                          style: TextStyle(
                            color: isLight ? Colors.black : Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('👋', style: TextStyle(fontSize: 24)),
                    ],
                  ),
                ],
              ),
            ),
            if ((employee?.photoUrl ?? '').isNotEmpty)
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(employee?.photoUrl ?? ''),
              )
            else
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.gold.withValues(alpha: 0.2),
                child: Text(
                  firstName.isNotEmpty ? firstName[0].toUpperCase() : 'S',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
          ],
        ),
        if (dept.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3), width: 1),
            ),
            child: Text(
              dept.toUpperCase(),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        // StandBy Weather & Clock Capsule
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isLight
                ? Colors.white.withValues(alpha: 0.9)
                : const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isLight
                  ? Colors.black.withValues(alpha: 0.06)
                  : Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(weatherIcon, color: weatherColor, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.toUpperCase(),
                      style: TextStyle(
                        color: isLight
                            ? Colors.black.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '$temp • $cond',
                      style: TextStyle(
                        color: isLight ? Colors.black : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isLight
                      ? Colors.grey.shade100
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.tv_rounded,
                        size: 14,
                        color: isLight ? Colors.black87 : Colors.white.withValues(alpha: 0.87)),
                    const SizedBox(width: 6),
                    Text(
                      'TV SYNCED',
                      style: TextStyle(
                        color: isLight ? Colors.black87 : Colors.white.withValues(alpha: 0.87),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroVotingCard(
      AsyncValue<VotingPeriod?> periodVal, bool isLight) {
    return periodVal.when(
      loading: () => _buildGlassCard(
        isLight: isLight,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(color: AppColors.gold),
          ),
        ),
      ),
      error: (e, st) => _buildGlassCard(
        isLight: isLight,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Color(0xFFFF6B6B), size: 40),
              const SizedBox(height: 12),
              Text(
                'Could not load voting status',
                style: TextStyle(
                  color: isLight ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap retry to refresh connection with the office display.',
                style: TextStyle(
                  color: isLight
                      ? Colors.black.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.6),
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(currentPeriodProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Retry Connection',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
      data: (period) {
        if (period == null || period.status == VotingStatus.upcoming) {
          return _buildHeroContainer(
            isLight: isLight,
            accentColor: Colors.blueAccent,
            icon: Icons.hourglass_top_rounded,
            badgeText: 'COMING SOON',
            title: 'Staff of the Month Voting Opens Soon',
            subtitle:
                'Check back once nominations are finalized and the voting window officially opens.',
            actionButton: null,
          );
        }

        if (period.status == VotingStatus.closed) {
          return _buildHeroContainer(
            isLight: isLight,
            accentColor: Colors.purpleAccent,
            icon: Icons.lock_clock_rounded,
            badgeText: 'VOTING CLOSED',
            title: 'Ballots Are Being Tallied',
            subtitle:
                'This month\'s voting window has closed. Keep an eye on the office display for the live celebration!',
            actionButton: null,
          );
        }

        if (period.status == VotingStatus.reveal) {
          final winnerVal = ref.watch(winnerProvider(period.winnerId));
          return winnerVal.when(
            loading: () => _buildGlassCard(
                isLight: isLight,
                child: const Center(
                    child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(color: AppColors.gold),
                ))),
            error: (_, __) => const SizedBox.shrink(),
            data: (winner) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isLight
                        ? [const Color(0xFFFFF9E6), const Color(0xFFFFF0B3)]
                        : [
                            const Color(0xFF2A2300),
                            const Color(0xFF1E1C0A),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.emoji_events_rounded,
                            color: AppColors.gold, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          'WINNER ANNOUNCED',
                          style: TextStyle(
                            color: isLight ? Colors.black : const Color(0xFFFFD60A),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if ((winner?.photoUrl ?? '').isNotEmpty)
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(winner?.photoUrl ?? ''),
                      )
                    else
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.gold,
                        child: Icon(Icons.person_rounded,
                            size: 40, color: Colors.black),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      winner?.name ?? 'Alex Rivera',
                      style: TextStyle(
                        color: isLight ? Colors.black : Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if ((winner?.department ?? '').isNotEmpty)
                      Text(
                        (winner?.department ?? '').toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 0.6,
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      (period.celebrationMessage ?? '').isNotEmpty
                          ? (period.celebrationMessage ?? '')
                          : 'Congratulations on being voted Staff of the Month! Thank you for your outstanding dedication!',
                      style: TextStyle(
                        color: isLight
                            ? Colors.black.withValues(alpha: 0.7)
                            : Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          );
        }

        // Active Voting Status
        final hasVotedVal = ref.watch(hasVotedProvider);
        return hasVotedVal.when(
          loading: () => _buildGlassCard(
            isLight: isLight,
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(color: AppColors.gold),
              ),
            ),
          ),
          error: (e, st) => _buildHeroContainer(
            isLight: isLight,
            accentColor: AppColors.gold,
            icon: Icons.how_to_vote_rounded,
            badgeText: 'VOTING OPEN',
            title: 'Staff of the Month Ballot',
            subtitle:
                'Cast your vote now to recognize your standout teammate this month.',
            actionButton: _buildActionButton(
              label: 'Cast Your Vote Now ⚡',
              onTap: widget.onNavigateToVote,
            ),
          ),
          data: (hasVoted) {
            if (hasVoted) {
              return _buildHeroContainer(
                isLight: isLight,
                accentColor: const Color(0xFF34C759), // iOS green
                icon: Icons.check_circle_rounded,
                badgeText: 'SUBMITTED',
                title: 'Your Vote is Registered',
                subtitle:
                    'Thank you for recognizing excellence! The results will be unveiled soon on the office display.',
                actionButton: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34C759).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF34C759), width: 1),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.how_to_vote_rounded,
                          color: Color(0xFF34C759), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Ballot Received & Locked',
                        style: TextStyle(
                          color: Color(0xFF34C759),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return _buildHeroContainer(
              isLight: isLight,
              accentColor: AppColors.gold,
              icon: Icons.how_to_vote_rounded,
              badgeText: 'ACTION REQUIRED',
              title: 'Vote For Staff of the Month',
              subtitle:
                  'Who made the biggest impact? Cast your official ballot before the deadline closes.',
              actionButton: _buildActionButton(
                label: 'Cast Your Vote Now ⚡',
                onTap: widget.onNavigateToVote,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeroContainer({
    required bool isLight,
    required Color accentColor,
    required IconData icon,
    required String badgeText,
    required String title,
    required String subtitle,
    required Widget? actionButton,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: isLight ? 0.08 : 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: isLight ? Colors.black : Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: isLight
                  ? Colors.black.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (actionButton != null) ...[
            const SizedBox(height: 20),
            actionButton,
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required bool isLight, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: isLight ? Colors.white : const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isLight
              ? Colors.black.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildOfficeHighlights(List<SlideItem> slides, bool isLight) {
    final activeSlides = slides.where((s) => s.enabled).toList();

    final announcements =
        activeSlides.where((s) => s.type == 'announcement').toList();
    final events =
        activeSlides.where((s) => s.type == 'upcoming_event').toList();
    final celebrations =
        activeSlides.where((s) => s.type == 'birthday').toList();
    final galleries = activeSlides.where((s) => s.type == 'gallery').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Row(
          children: [
            Icon(Icons.dashboard_customize_rounded,
                color: isLight ? Colors.black87 : Colors.white.withValues(alpha: 0.87), size: 20),
            const SizedBox(width: 8),
            Text(
              'Office Highlights & StandBy Feed',
              style: TextStyle(
                color: isLight ? Colors.black : Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 1. ANNOUNCEMENTS
        if (announcements.isNotEmpty) ...[
          ...announcements.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isLight
                        ? const Color(0xFFFFF5E6)
                        : const Color(0xFF2B1F0A),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.campaign_rounded,
                            color: AppColors.gold, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title.isNotEmpty ? s.title : 'OFFICE NOTICE',
                              style: TextStyle(
                                color: isLight ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.text,
                              style: TextStyle(
                                color: isLight
                                    ? Colors.black.withValues(alpha: 0.75)
                                    : Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 8),
        ],

        // 2. CELEBRATIONS & BIRTHDAYS
        if (celebrations.isNotEmpty) ...[
          ...celebrations.map((s) {
            final isStaffOfMonth = s.celebrationType == 'staff_of_month';
            final awardDateStr = s.awardMonthYear.isNotEmpty
                ? s.awardMonthYear.toUpperCase()
                : DateFormat('MMMM yyyy').format(DateTime.now()).toUpperCase();
            final titleText = isStaffOfMonth
                ? '🏆 STAFF OF THE MONTH ($awardDateStr)'
                : '🎂 HAPPY BIRTHDAY!';
            final accentColor = isStaffOfMonth ? AppColors.gold : Colors.pinkAccent;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isLight
                      ? (isStaffOfMonth ? const Color(0xFFFFF9E6) : const Color(0xFFFFF0F5))
                      : (isStaffOfMonth ? const Color(0xFF2B2200) : const Color(0xFF2A121E)),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    if (s.photoUrl.isNotEmpty)
                      CircleAvatar(
                        radius: 26,
                        backgroundImage: NetworkImage(s.photoUrl),
                      )
                    else
                      CircleAvatar(
                        radius: 26,
                        backgroundColor:
                            accentColor.withValues(alpha: 0.2),
                        child: Icon(
                          isStaffOfMonth
                              ? Icons.emoji_events_rounded
                              : Icons.cake_rounded,
                          color: accentColor,
                          size: 26,
                        ),
                      ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleText,
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.employeeName.isNotEmpty
                                ? s.employeeName
                                : 'Teammate',
                            style: TextStyle(
                              color: isLight ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                          if (s.department.isNotEmpty)
                            Text(
                              s.department,
                              style: TextStyle(
                                color: isLight
                                    ? Colors.black.withValues(alpha: 0.5)
                                    : Colors.white.withValues(alpha: 0.5),
                                fontSize: 12,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            s.message,
                            style: TextStyle(
                              color: isLight
                                  ? Colors.black.withValues(alpha: 0.7)
                                  : Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],

        // 3. UPCOMING EVENTS
        if (events.isNotEmpty) ...[
          ...events.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isLight
                        ? const Color(0xFFEFF5FF)
                        : const Color(0xFF101B2E),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.blueAccent.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.event_note_rounded,
                            color: Colors.blueAccent, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${s.eventDate.toUpperCase()} • ${s.eventTime}',
                              style: const TextStyle(
                                color: Colors.blueAccent,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.title.isNotEmpty
                                  ? s.title
                                  : 'Upcoming Event',
                              style: TextStyle(
                                color: isLight ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            if (s.eventLocation.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 13,
                                      color: isLight
                                          ? Colors.black54
                                          : Colors.white.withValues(alpha: 0.6)),
                                  const SizedBox(width: 4),
                                  Text(
                                    s.eventLocation,
                                    style: TextStyle(
                                      color: isLight
                                          ? Colors.black.withValues(alpha: 0.6)
                                          : Colors.white.withValues(alpha: 0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 8),
        ],

        // 4. GALLERY REEL
        if (galleries.isNotEmpty && galleries.any((g) => g.galleryUrls.isNotEmpty)) ...[
          const SizedBox(height: 8),
          Text(
            'Recent Office Captures',
            style: TextStyle(
              color: isLight ? Colors.black87 : Colors.white.withValues(alpha: 0.87),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 140,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                for (final g in galleries)
                  for (int i = 0; i < g.galleryUrls.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Container(
                        width: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: isLight
                              ? Colors.grey.shade200
                              : const Color(0xFF2C2C2E),
                          image: DecorationImage(
                            image: NetworkImage(g.galleryUrls[i]),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: (i < g.galleryIsVideo.length &&
                                g.galleryIsVideo[i] == true)
                            ? const Center(
                                child: CircleAvatar(
                                  backgroundColor: Colors.black54,
                                  child: Icon(Icons.play_arrow_rounded,
                                      color: Colors.white),
                                ),
                              )
                            : null,
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
