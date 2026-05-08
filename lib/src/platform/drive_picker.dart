import 'package:flutter/widgets.dart';

import 'drive_picker_stub.dart'
    if (dart.library.html) 'drive_picker_web.dart'
    as impl;

/// Opens a file picker. On web this uses a DOM file input (and can be extended
/// to call the Google Picker JS API). On non-web platforms this is a noop
/// stub that returns null.
Future<String?> pickDriveFile(BuildContext context) =>
    impl.pickDriveFile(context);
