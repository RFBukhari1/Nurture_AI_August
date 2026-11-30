import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Native mobile/desktop implementation using image_picker.
/// Automatically resizes to max 320x320 JPEG (quality 82) to keep SharedPreferences & Firestore fast.
Future<String?> pickProfilePhotoBase64() async {
  try {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 320,
      maxHeight: 320,
      imageQuality: 82,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    return base64Encode(bytes);
  } catch (e) {
    debugPrint('[ProfilePhotoPicker] Native pick error: $e');
    return null;
  }
}
