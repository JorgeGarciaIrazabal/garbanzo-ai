import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import 'package:garbanzo_ai/features/chat/services/audio_service.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/voice_recording_types.dart';

/// Web/WASM voice recording implementation (no `dart:io` dependencies).
class VoiceRecordingHelper {
  AudioRecorder? _recorder;

  Future<bool> startRecording() async {
    _recorder = AudioRecorder();
    final hasPermission = await _recorder!.hasPermission();
    if (!hasPermission) {
      unawaited(_recorder?.dispose());
      _recorder = null;
      throw const VoiceRecordingException('Microphone permission denied');
    }
    try {
      await _recorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: '',
      );
      return true;
    } catch (e) {
      unawaited(_recorder?.dispose());
      _recorder = null;
      throw VoiceRecordingException('Failed to start recording: $e');
    }
  }

  Future<VoiceRecordingResult?> stopAndTranscribe() async {
    final recording = await stopRecording();
    if (recording == null) return null;
    final result = await AudioService.instance.transcribeAudio(
      recording.bytes,
      recording.filename,
    );
    return VoiceRecordingResult(
      transcript: result.text,
      language: result.language,
    );
  }

  Future<RecordedAudio?> stopRecording() async {
    final blobUrl = await _recorder?.stop();
    unawaited(_recorder?.dispose());
    _recorder = null;
    if (blobUrl == null || blobUrl.isEmpty) {
      return null;
    }
    try {
      final response = await Dio().get<List<int>>(
        blobUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(response.data ?? const <int>[]);
      if (bytes.isEmpty) {
        throw const VoiceRecordingException(
          'Recording failed — audio clip is empty',
        );
      }
      return RecordedAudio(
        bytes: bytes,
        filename: 'garbanzo_voice_${DateTime.now().millisecondsSinceEpoch}.wav',
      );
    } catch (e) {
      if (e is VoiceRecordingException) rethrow;
      debugPrint('STT web blob fetch failed: $e');
      throw VoiceRecordingException('Failed to read recorded audio: $e');
    }
  }

  void dispose() {
    unawaited(_recorder?.dispose());
    _recorder = null;
  }
}
