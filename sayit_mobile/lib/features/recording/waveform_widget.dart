import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import '../../core/audio/audio_recorder_service.dart';

class WaveformWidget extends ConsumerWidget {
  const WaveformWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recorder = ref.watch(audioRecorderProvider);

    return StreamBuilder<Amplitude>(
      stream: recorder.amplitudeStream,
      builder: (context, snapshot) {
        final amplitude = snapshot.data?.current ?? -60.0;
        // Normalize: -60dB (silence) to 0dB (max) → 0.0 to 1.0
        final normalized = ((amplitude + 60) / 60).clamp(0.0, 1.0);

        return CustomPaint(
          painter: _WaveformPainter(
            level: normalized,
            color: Theme.of(context).colorScheme.primary,
          ),
          size: const Size(double.infinity, 80),
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final double level;
  final Color color;
  static final _random = Random(42);

  _WaveformPainter({required this.level, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    const barCount = 30;
    final barWidth = size.width / (barCount * 2);
    final centerY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final x = (i * 2 + 1) * barWidth;
      // Create varied heights based on level + pseudo-random variation
      final variation = 0.3 + 0.7 * _random.nextDouble();
      final barHeight =
          (size.height * 0.1) + (size.height * 0.8 * level * variation);
      final halfHeight = barHeight / 2;

      canvas.drawLine(
        Offset(x, centerY - halfHeight),
        Offset(x, centerY + halfHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      oldDelegate.level != level;
}
