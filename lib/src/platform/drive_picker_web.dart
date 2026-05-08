import 'dart:async';
import 'dart:html' as html;

import 'package:flutter/material.dart';

/// Web implementation: opens a hidden file input and returns the selected
/// file's name. This is a safe fallback; integrating the Google Picker API
/// requires API keys and OAuth and can be added later.
Future<String?> pickDriveFile(BuildContext context) async {
  final Completer<String?> completer = Completer<String?>();

  final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
  uploadInput.accept = '*/*';
  uploadInput.multiple = false;
  uploadInput.style.display = 'none';

  void cleanup() {
    uploadInput.remove();
  }

  uploadInput.onChange.listen((html.Event e) {
    final List<html.File>? files = uploadInput.files;
    if (files != null && files.isNotEmpty) {
      completer.complete(files.first.name);
    } else {
      completer.complete(null);
    }
    cleanup();
  });

  // Add to DOM and trigger click
  html.document.body?.append(uploadInput);
  uploadInput.click();

  // Return selected file name (or null if cancelled)
  return completer.future;
}
