import 'package:flutter/material.dart';

import '../../../models/nominee_result.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/glass_container.dart';

/// Signature element of the dashboard: a physical podium rather than a
/// generic bar chart. Height and glow encode rank; everyone below the top
/// three reads as a calm ranked list so the podium stays the one bold move.
class LivePodium extends StatelessWidget {
  const LivePodium({super.key, required this.results});

  final List<NomineeResult> results;

  @override
  Widget build(BuildContext context) {
    final top3 = results.take(3).toList();
    final rest = results.skip(3).toList();
    final maxVotes =
        results.isEmpty ? 1 : results.map((r) => r.votes).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        if (top3.isNotEmpty) _Podium(top3: top3),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: ListView.separated(
              itemCount: rest.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = rest[i];
                return _RankRow(
                  rank: i + 4,
                  result: r,
                  fraction: maxVotes == 0 ? 0 : r.votes / maxVotes,
                );
              },
            ),
          ),
        ] else
          const Spacer(),
      ],
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.top3});
  final List<NomineeResult> top3;

  @override
  Widget build(BuildContext context) {
    // Order visually as 2nd, 1st, 3rd like a real podium.
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight.clamp(260.0, 380.0)
            : 380.0;

        return SizedBox(
          height: totalHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (second != null)
                Flexible(child: _PodiumColumn(result: second, rank: 2, height: 180, color: AppColors.rank2)),
              if (second != null) const SizedBox(width: 12),
              if (first != null)
                Flexible(child: _PodiumColumn(result: first, rank: 1, height: 230, color: AppColors.rank1)),
              if (third != null) const SizedBox(width: 12),
              if (third != null)
                Flexible(child: _PodiumColumn(result: third, rank: 3, height: 130, color: AppColors.rank3)),
            ],
          ),
        );
      },
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.result,
    required this.rank,
    required this.height,
    required this.color,
  });

  final NomineeResult result;
  final int rank;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.max,
      children: [
        CircleAvatar(
          radius: rank == 1 ? 38 : 30,
          backgroundColor: AppColors.surface,
          backgroundImage: result.employee.photoUrl != null
              ? NetworkImage(result.employee.photoUrl!)
              : null,
          child: result.employee.photoUrl == null
              ? Text(
                  result.employee.name.isNotEmpty
                      ? result.employee.name[0].toUpperCase()
                      : '?',
                  style: Theme.of(context).textTheme.headlineMedium,
                )
              : null,
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            result.employee.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '${result.votes} votes',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            width: 140,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.08)],
              ),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.md)),
              border: Border.all(color: color.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: rank == 1 ? 0.35 : 0.15),
                    blurRadius: 30,
                    spreadRadius: rank == 1 ? 4 : 0),
              ],
            ),
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 12),
            child: Text('$rank',
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(color: color)),
          ),
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow(
      {required this.rank, required this.result, required this.fraction});

  final int rank;
  final NomineeResult result;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text('$rank',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(result.employee.name,
                style: Theme.of(context).textTheme.bodyLarge),
          ),
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: fraction.clamp(0, 1)),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.periwinkle),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text('${result.votes}',
              style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
