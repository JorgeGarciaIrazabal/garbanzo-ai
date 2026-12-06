/// Platform-adaptive voice recording facade (native `dart:io` + web/WASM).
library;

export 'package:garbanzo_ai/features/chat/widgets/input/voice_recording_types.dart';
export 'package:garbanzo_ai/features/chat/widgets/input/voice_recording_helper_stub.dart'
    if (dart.library.io) 'package:garbanzo_ai/features/chat/widgets/input/voice_recording_helper_io.dart';
