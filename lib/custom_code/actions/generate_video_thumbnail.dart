// Automatic FlutterFlow imports
import '/flutter_flow/flutter_flow_util.dart';
// Imports other custom actions
// Imports custom functions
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
