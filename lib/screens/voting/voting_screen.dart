import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/employee.dart';
import '../../models/voting_period.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_container.dart';
import 'widgets/nominee_card.dart';

class VotingScreen extends ConsumerStatefulWidget {
  const VotingScreen({super.key});

  @override
  ConsumerState<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends ConsumerState<VotingScreen> {
  String? _selectedId;
  bool _submitting = false;
  String? _error;

  Future<void> _confirmVote(String periodId) async {
    if (_selectedId == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(firestoreServiceProvider).castVote(
            periodId: periodId,
            nomineeId: _selectedId!,
          );
      ref.invalidate(hasVotedProvider);
      if (mounted) context.go('/vote-success');
    } catch (e) {
      setState(() =>
          _error = "Couldn't submit your vote — you may have already voted.");
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final period = ref.watch(currentPeriodProvider);
    final employee = ref.watch(currentEmployeeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff of the Month'),
      ),
      body: period.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => _ErrorCard(
          title: 'Could not load voting period',
          subtitle: 'Please check your connection and retry.',
          onRetry: () => ref.invalidate(currentPeriodProvider),
        ),
        data: (p) {
          if (p == null || p.status == VotingStatus.upcoming) {
            return const _EmptyState(
              icon: Icons.hourglass_top_rounded,
              title: 'Voting opens soon',
              subtitle: 'Check back once nominations are finalized.',
            );
          }
          if (p.status == VotingStatus.closed) {
            return const _EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: "This month's voting has closed",
              subtitle: 'See the winner on the office display.',
            );
          }
          if (p.status == VotingStatus.reveal) {
            return const _EmptyState(
              icon: Icons.emoji_events_rounded,
              title: 'The winner has been announced!',
              subtitle: 'Head to the TV to see the celebration.',
            );
          }

          final hasVoted = ref.watch(hasVotedProvider);
          return hasVoted.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => _ErrorCard(
              title: 'Could not verify ballot status',
              subtitle: 'Please tap retry to refresh your voting status.',
              onRetry: () {
                ref.invalidate(currentPeriodProvider);
                ref.invalidate(hasVotedProvider);
              },
            ),
            data: (voted) {
              if (voted) {
                return const _EmptyState(
                  icon: Icons.how_to_vote_rounded,
                  title: "You've already voted",
                  subtitle: 'Thanks for taking part this month!',
                );
              }
              final nominees = ref.watch(nomineesProvider);
              return nominees.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, st) => _ErrorCard(
                  title: 'Could not load nominees list',
                  subtitle: 'Tap retry to fetch the latest nominee roster.',
                  onRetry: () => ref.invalidate(nomineesProvider),
                ),
                data: (list) {
                  final myId = employee.valueOrNull?.id;
                  final ballot =
                      list.where((e) => e.id != myId).toList(); // no self-vote
                  if (ballot.isEmpty) {
                    return const _EmptyState(
                      icon: Icons.person_search_rounded,
                      title: 'No eligible staff found',
                      subtitle:
                          'Ask your admin to add staff profiles in Settings so you can cast your vote.',
                    );
                  }

                  final deptMap = <String, List<Employee>>{};
                  for (final e in ballot) {
                    final d = e.department.trim().isEmpty
                        ? 'General / Unassigned'
                        : e.department.trim();
                    deptMap.putIfAbsent(d, () => []).add(e);
                  }
                  final sortedDepts = deptMap.keys.toList()
                    ..sort((a, b) =>
                        a.toLowerCase().compareTo(b.toLowerCase()));
                  for (final d in sortedDepts) {
                    deptMap[d]!.sort((a, b) =>
                        a.name.toLowerCase().compareTo(b.name.toLowerCase()));
                  }

                  final listItems = <Widget>[];
                  for (final d in sortedDepts) {
                    listItems.add(
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 16, bottom: 8, left: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.folder_shared_rounded,
                                size: 16, color: AppColors.gold),
                            const SizedBox(width: 8),
                            Text(
                              d.toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.black87
                                    : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                    for (final e in deptMap[d]!) {
                      listItems.add(
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: NomineeCard(
                            employee: e,
                            selected: _selectedId == e.id,
                            onTap: () =>
                                setState(() => _selectedId = e.id),
                          ),
                        ),
                      );
                    }
                  }

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                        child: Text(
                          'Pick this month\'s standout teammate',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: listItems,
                        ),
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm),
                          child: Text(_error!,
                              style:
                                  const TextStyle(color: Color(0xFFFF6B6B))),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          110, // clear floating taskbar
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _selectedId == null || _submitting
                                ? null
                                : () => _confirmVote(p.id),
                            child: _submitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.black),
                                  )
                                : const Text('Submit vote'),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: AppColors.gold),
              const SizedBox(height: AppSpacing.md),
              Text(title,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xs),
              Text(subtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.title,
    required this.subtitle,
    required this.onRetry,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 48, color: Color(0xFFFF6B6B)),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, color: Colors.black),
                label: const Text('Retry connection',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
