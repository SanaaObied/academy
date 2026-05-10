import 'dart:async';
import 'dart:html' as html;

import 'package:flutter/material.dart';

/// Web implementation: opens a hidden file input and returns the selected
/// file as a data URL so the UI can preview it without a backend.
Future<String?> pickDriveFile(BuildContext context) async {
  final Completer<String?> completer = Completer<String?>();

  final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
  uploadInput.accept = 'image/*';
  uploadInput.multiple = false;
  uploadInput.style.display = 'none';

  void cleanup() {
    uploadInput.remove();
  }

  uploadInput.onChange.listen((html.Event e) {
    final List<html.File>? files = uploadInput.files;
    if (files != null && files.isNotEmpty) {
      final html.File file = files.first;
      final html.FileReader reader = html.FileReader();

      reader.onLoadEnd.listen((html.ProgressEvent event) {
        completer.complete(reader.result as String?);
        cleanup();
      });
      reader.onError.listen((html.Event event) {
        completer.complete(null);
        cleanup();
      });

      reader.readAsDataUrl(file);
    } else {
      completer.complete(null);
      cleanup();
    }
  });

  // Add to DOM and trigger click
  html.document.body?.append(uploadInput);
  uploadInput.click();

  // Return selected file name (or null if cancelled)
  return completer.future;
}
