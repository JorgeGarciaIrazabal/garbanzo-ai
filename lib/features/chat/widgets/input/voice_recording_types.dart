import 'dart:typed_data';

/// Result of a completed voice recording + transcription.
class VoiceRecordingResult {
  const VoiceRecordingResult({required this.transcript, this.language});
  final String transcript;

  /// ISO 639-1 language STT detected in the clip, null if unknown. Talk Mode
  /// uses it to reply in the language the user spoke (idea 13.4).
  final String? language;
}

class RecordedAudio {
  const RecordedAudio({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

class VoiceRecordingException implements Exception {
  const VoiceRecordingException(this.message);
  final String message;

  @override
  String toString() => message;
}
