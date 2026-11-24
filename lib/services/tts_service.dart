export 'tts_service_mobile.dart'
    if (dart.library.js_interop) 'tts_service_web.dart'
    if (dart.library.html) 'tts_service_web.dart';
