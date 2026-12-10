import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

void showConfettiCelebration(
  BuildContext context, {
  Duration duration = const Duration(seconds: 6),
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ConfettiCelebrationOverlay(
      duration: duration,
      onFinished: () {
        if (entry.mounted) entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

class _ConfettiCelebrationOverlay extends StatefulWidget {
  const _ConfettiCelebrationOverlay({
    required this.duration,
    required this.onFinished,
  });

  final Duration duration;
  final VoidCallback onFinished;

  @override
  State<_ConfettiCelebrationOverlay> createState() =>
      _ConfettiCelebrationOverlayState();
}

class _ConfettiCelebrationOverlayState
    extends State<_ConfettiCelebrationOverlay> {
  late final ConfettiController _controller = ConfettiController(
    duration: widget.duration,
  );
  Timer? _removalTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.play();
      _removalTimer = Timer(widget.duration, widget.onFinished);
    });
  }

  @override
  void dispose() {
    _removalTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ConfettiWidget(
          confettiController: _controller,
          blastDirectionality: BlastDirectionality.explosive,
          emissionFrequency: 0.04,
          numberOfParticles: 20,
          gravity: 0.2,
          colors: const [
            Color(0xFF022A3A),
            Color(0xFFBEC6A2),
            Color(0xFFFFC857),
            Color(0xFFFFFFFF),
          ],
        ),
      ),
    );
  }
}
