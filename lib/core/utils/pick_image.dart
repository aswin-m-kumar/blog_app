import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

Future<File?> pickImage() async {
  try {
    final xFile = await ImagePicker().pickImage(
    imageQuality: 50,
    maxHeight: 500,
    maxWidth: 500,
    source: ImageSource.gallery
    );
    if (xFile != null) {
      return File(xFile.path);
    }
    return null;
  } catch (e) {
    debugPrint("Error picking image: $e");
    return null;
  }
}
