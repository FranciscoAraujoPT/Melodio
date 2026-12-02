// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:typed_data';
import '/flutter_flow/uploaded_file.dart';

/// Converts a list of MediaFilePickerStruct to a list of FFUploadedFile
Future<List<FFUploadedFile>> convertMediaFilesToFFUploadedFilesAction(
    List<MediaFilePickerStruct> mediaFiles) async {
  // Skip files with empty bytesList and convert to FFUploadedFile
  return mediaFiles
      .where((file) => file.bytesList.isNotEmpty)
      .map((file) => FFUploadedFile(
            name: file.filename,
            bytes: Uint8List.fromList(file.bytesList),
          ))
      .toList();
}
// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
