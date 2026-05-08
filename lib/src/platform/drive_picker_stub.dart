import 'package:flutter/material.dart';

/// Stubbed picker for non-web platforms. Returns null and shows a SnackBar
/// informing the user that a web Drive picker is not available in this build.
Future<String?> pickDriveFile(BuildContext context) async {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Drive picker is only available in the web build (fallback).',
      ),
    ),
  );
  return null;
}
