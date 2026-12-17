import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

/// Plays once when a countdown reaches zero. [animation] is one of
/// kCountdownEndAnimations's keys ('confetti', 'fireworks', 'pulse', 'none').
class CountdownCelebration extends StatefulWidget {
  final String animation;

  const CountdownCelebration({super.key, required this.animation});

  @override
  State<CountdownCelebration> createState() => _CountdownCelebrationState();
}

class _CountdownCelebrationState extends State<CountdownCelebration>
    with SingleTickerProviderStateMixin {
  ConfettiController? _confettiController;
  AnimationController? _pulseController;

  @override
  void initState() {
    super.initState();
    switch (widget.animation) {
      case 'confetti':
      case 'fireworks':
        _confettiController = ConfettiController(duration: const Duration(seconds: 3))
          ..play();
      case 'pulse':
        _pulseController = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 900),
        )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _confettiController?.dispose();
    _pulseController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.animation) {
      case 'confetti':
        return IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController!,
              blastDirection: pi / 2,
              numberOfParticles: 24,
              maxBlastForce: 20,
              minBlastForce: 8,
              gravity: 0.3,
              shouldLoop: false,
            ),
          ),
        );
      case 'fireworks':
        return IgnorePointer(
          child: Stack(
            children: [
              Align(
                alignment: const Alignment(-0.5, -0.6),
                child: ConfettiWidget(
                  confettiController: _confettiController!,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 18,
                  maxBlastForce: 14,
                  minBlastForce: 6,
                  gravity: 0.15,
                  shouldLoop: false,
                ),
              ),
              Align(
                alignment: const Alignment(0.5, -0.4),
                child: ConfettiWidget(
                  confettiController: _confettiController!,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 18,
                  maxBlastForce: 14,
                  minBlastForce: 6,
                  gravity: 0.15,
                  shouldLoop: false,
                ),
              ),
            ],
          ),
        );
      case 'pulse':
        return IgnorePointer(
          child: Center(
            child: AnimatedBuilder(
              animation: _pulseController!,
              builder: (context, child) {
                final t = _pulseController!.value;
                return Opacity(
                  opacity: (1 - t * 0.7).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 1 + t * 0.5,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.15),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
