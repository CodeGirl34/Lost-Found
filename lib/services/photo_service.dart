import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  static const int maxBase64Length = 900000;

  Future<String?> pick(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: 900,
      maxHeight: 900,
      imageQuality: 55,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final text = base64Encode(bytes);
    if (text.length > maxBase64Length) {
      throw Exception('That photo is too big. Try another one.');
    }
    return text;
  }
}
