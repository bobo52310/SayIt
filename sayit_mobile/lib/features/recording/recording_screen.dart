import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/transcription_service.dart';
import 'waveform_widget.dart';

class RecordingScreen extends ConsumerWidget {
  const RecordingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(transcriptionServiceProvider);
    final service = ref.read(transcriptionServiceProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text('SayIt', style: theme.textTheme.headlineMedium),
          const Spacer(),

          // Status display
          _StatusSection(status: status),

          const SizedBox(height: 32),

          // Waveform (visible during recording)
          if (status.state == VoiceFlowState.recording)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: SizedBox(height: 80, child: WaveformWidget()),
            ),

          const Spacer(),

          // Result display
          if (status.state == VoiceFlowState.done &&
              status.transcribedText != null)
            _ResultCard(
              text: status.transcribedText!,
              onCopy: () {
                Clipboard.setData(
                    ClipboardData(text: status.transcribedText!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Copied to clipboard'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              onDismiss: () => service.reset(),
            ),

          // FAB area
          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: _RecordButton(
              state: status.state,
              onTap: () async {
                switch (status.state) {
                  case VoiceFlowState.idle:
                  case VoiceFlowState.done:
                  case VoiceFlowState.error:
                    await service.startRecording();
                  case VoiceFlowState.recording:
                    await service.stopAndTranscribe();
                  case VoiceFlowState.transcribing:
                  case VoiceFlowState.enhancing:
                    break; // Processing, ignore taps
                }
              },
              onLongPressStart: () async {
                if (status.state == VoiceFlowState.idle ||
                    status.state == VoiceFlowState.done ||
                    status.state == VoiceFlowState.error) {
                  await service.startRecording();
                }
              },
              onLongPressEnd: () async {
                if (status.state == VoiceFlowState.recording) {
                  await service.stopAndTranscribe();
                }
              },
              colorScheme: colorScheme,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  final VoiceFlowStatus status;

  const _StatusSection({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, label) = switch (status.state) {
      VoiceFlowState.idle => (Icons.mic_none, 'Tap or hold to record'),
      VoiceFlowState.recording => (Icons.mic, 'Recording...'),
      VoiceFlowState.transcribing => (Icons.sync, 'Transcribing...'),
      VoiceFlowState.enhancing => (Icons.auto_fix_high, 'Enhancing...'),
      VoiceFlowState.done => (Icons.check_circle, 'Done'),
      VoiceFlowState.error => (Icons.error_outline, status.errorMessage ?? 'Error'),
    };

    return Column(
      children: [
        Icon(icon, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text(label, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String text;
  final VoidCallback onCopy;
  final VoidCallback onDismiss;

  const _ResultCard({
    required this.text,
    required this.onCopy,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(text, maxLines: 5, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Dismiss'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  final VoiceFlowState state;
  final VoidCallback onTap;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;
  final ColorScheme colorScheme;

  const _RecordButton({
    required this.state,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressEnd,
    required this.colorScheme,
  });

  bool get _isProcessing =>
      state == VoiceFlowState.transcribing ||
      state == VoiceFlowState.enhancing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isProcessing ? null : onTap,
      onLongPressStart: _isProcessing ? null : (_) => onLongPressStart(),
      onLongPressEnd: _isProcessing ? null : (_) => onLongPressEnd(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: state == VoiceFlowState.recording ? 88 : 72,
        height: state == VoiceFlowState.recording ? 88 : 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: state == VoiceFlowState.recording
              ? colorScheme.error
              : _isProcessing
                  ? colorScheme.surfaceContainerHighest
                  : colorScheme.primary,
          boxShadow: [
            BoxShadow(
              color: (state == VoiceFlowState.recording
                      ? colorScheme.error
                      : colorScheme.primary)
                  .withValues(alpha: 0.3),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: _isProcessing
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : Icon(
                state == VoiceFlowState.recording ? Icons.stop : Icons.mic,
                color: colorScheme.onPrimary,
                size: 32,
              ),
      ),
    );
  }
}
