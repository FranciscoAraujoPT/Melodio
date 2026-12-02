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
import 'package:video_thumbnail/video_thumbnail.dart';
import '/backend/storage/storage.dart';
import 'package:uuid/uuid.dart';

Future<String?> generateVideoThumbnail(String videoPath) async {
  try {
    // Generate thumbnail as bytes
    final Uint8List? bytes = await VideoThumbnail.thumbnailData(
      video: videoPath,
      imageFormat: ImageFormat.PNG,
      maxHeight: 200, // thumbnail height
      quality: 75,
    );

    if (bytes == null) return null;

    // Create unique file name
    final fileName = "thumbnails/${const Uuid().v4()}.png";

    // Upload and return the public URL
    return await uploadData(fileName, bytes, contentType: 'image/png');
  } catch (e) {
    print("Error generating or uploading thumbnail: $e");
    return null;
  }
}
