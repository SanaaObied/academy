import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

/// Native picker for non-web platforms. Opens the device file picker and
/// returns the selected image as a data URL so the profile preview can render
/// it the same way on every platform.
Future<String?> pickDriveFile(BuildContext context) async {
  final FilePickerResult? result = await FilePicker.platform.pickFiles(
    type: FileType.image,
    allowMultiple: false,
    withData: true,
  );

  if (result == null || result.files.isEmpty) {
    return null;
  }

  final PlatformFile file = result.files.first;
  final Uint8List? bytes = file.bytes;
  if (bytes == null) {
    return null;
  }

  final String mimeType =
      file.extension?.toLowerCase() == 'png'
          ? 'image/png'
          : file.extension?.toLowerCase() == 'jpg' ||
              file.extension?.toLowerCase() == 'jpeg'
          ? 'image/jpeg'
          : 'image/*';

  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}
