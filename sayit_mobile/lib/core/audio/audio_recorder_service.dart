import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

class RecordingResult {
  final String filePath;
  final int durationMs;

  const RecordingResult({required this.filePath, required this.durationMs});
}

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _recordingStartTime;
  String? _currentFilePath;

  Stream<Amplitude> get amplitudeStream =>
      Stream.periodic(const Duration(milliseconds: 100))
          .asyncMap((_) => _recorder.getAmplitude());

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    final id = const Uuid().v4();
    _currentFilePath = p.join(dir.path, 'recording_$id.wav');
    _recordingStartTime = DateTime.now();

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
        bitRate: 256000,
      ),
      path: _currentFilePath!,
    );
  }

  Future<RecordingResult?> stop() async {
    final path = await _recorder.stop();
    if (path == null || _recordingStartTime == null) return null;

    final durationMs =
        DateTime.now().difference(_recordingStartTime!).inMilliseconds;
    _recordingStartTime = null;

    return RecordingResult(filePath: path, durationMs: durationMs);
  }

  Future<void> cancel() async {
    await _recorder.stop();
    _recordingStartTime = null;
    if (_currentFilePath != null) {
      final file = File(_currentFilePath!);
      if (await file.exists()) await file.delete();
      _currentFilePath = null;
    }
  }

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}

final audioRecorderProvider = Provider<AudioRecorderService>((ref) {
  final service = AudioRecorderService();
  ref.onDispose(() => service.dispose());
  return service;
});
