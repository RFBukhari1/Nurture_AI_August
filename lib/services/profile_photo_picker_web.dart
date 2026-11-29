import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/foundation.dart';

/// Opens browser file picker and returns resized JPEG base64 string (or null if cancelled).
Future<String?> pickProfilePhotoBase64() async {
  try {
    if (!globalContext.has('nurturePickProfilePhoto')) {
      debugPrint('[ProfilePhotoPicker] window.nurturePickProfilePhoto not found');
      return null;
    }
    final promise = globalContext.callMethod<JSPromise<JSString?>>(
      'nurturePickProfilePhoto'.toJS,
    );
    final result = await promise.toDart;
    final b64 = result?.toDart ?? '';
    if (b64.isEmpty) return null;
    return b64;
  } catch (e) {
    debugPrint('[ProfilePhotoPicker] Web pick error: $e');
    return null;
  }
}
