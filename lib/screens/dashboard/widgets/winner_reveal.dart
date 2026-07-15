import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../models/employee.dart';
import '../../../theme/app_colors.dart';

class WinnerReveal extends StatefulWidget {
  const WinnerReveal({
    super.key,
    required this.winner,
    this.videoUrl,
    this.message,
  });

  final Employee? winner;
  final String? videoUrl;
  final String? message;

  @override
  State<WinnerReveal> createState() => _WinnerRevealState();
}

class _WinnerRevealState extends State<WinnerReveal> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    final url = widget.videoUrl;
    if (url != null && url.isNotEmpty) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(url))
        ..initialize().then((_) {
          if (mounted) setState(() {});
          _controller?.play();
          _controller?.setLooping(true);
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final winner = widget.winner;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.3,
              colors: [Color(0xFF241C0F), AppColors.background],
            ),
          ),
        ),
        const _ConfettiField(),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: const Icon(Icons.emoji_events_rounded,
                    color: AppColors.gold, size: 88),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Staff of the Month',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              if (winner != null)
                Text(winner.name, style: Theme.of(context).textTheme.displayLarge),
              if (widget.message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Text(
                    widget.message!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              if (_controller?.value.isInitialized ?? false) ...[
                const SizedBox(height: AppSpacing.lg),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: SizedBox(
                    width: 640,
                    child: AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: VideoPlayer(_controller!),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Lightweight, dependency-free confetti — enough sparkle for a TV moment
/// without pulling in a full particle package for v1.
class _ConfettiField extends StatefulWidget {
  const _ConfettiField();

  @override
  State<_ConfettiField> createState() => _ConfettiFieldState();
}

class _ConfettiFieldState extends State<_ConfettiField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _rand = Random();
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _pieces = List.generate(60, (_) => _ConfettiPiece(_rand));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _ConfettiPainter(_pieces, _controller.value),
        size: Size.infinite,
      ),
    );
  }
}

class _ConfettiPiece {
  final double x;
  final double speed;
  final double phase;
  final double size;
  final Color color;

  _ConfettiPiece(Random rand)
      : x = rand.nextDouble(),
        speed = 0.5 + rand.nextDouble(),
        phase = rand.nextDouble(),
        size = 4 + rand.nextDouble() * 6,
        color = [
          AppColors.gold,
          AppColors.periwinkle,
          AppColors.goldSoft,
          Colors.white,
        ][rand.nextInt(4)];
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);
  final List<_ConfettiPiece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final progress = (t * p.speed + p.phase) % 1.0;
      final dx = p.x * size.width + sin(progress * 6.28) * 12;
      final dy = progress * size.height;
      final paint = Paint()..color = p.color.withValues(alpha: 0.85);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(dx, dy), width: p.size, height: p.size * 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
