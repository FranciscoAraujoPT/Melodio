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

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!

import '/backend/storage/storage.dart';

/// Deletes all media files of a post from file storage.
/// Reads the post document, finds media URLs inside `mediaContent`
/// (`images`, `videos`, `sounds`) and attempts to delete them.
/// Ignores missing/invalid files.
Future<void> deletePostMedia(DocumentReference post) async {
  try {
    final snapshot = await post.get();
    if (!snapshot.exists) {
      print("Post document does not exist.");
      return;
    }

    final doc = snapshot.data() as Map<String, dynamic>? ?? {};
    // Media lives under 'mediaContent' (older documents may have it at the top level).
    final data = doc['mediaContent'] is Map
        ? Map<String, dynamic>.from(doc['mediaContent'] as Map)
        : doc;

    // --- Delete Images ---
    final List<dynamic>? images = data['images'] as List<dynamic>?;
    if (images != null) {
      for (final image in images) {
        final imageUrl = image['imageUrl'] as String?;
        if (imageUrl != null && imageUrl.isNotEmpty) {
          try {
            if (!await deleteFileByUrl(imageUrl)) throw 'not deleted';
          } catch (e) {
            print('Failed to delete image $imageUrl: $e');
          }
        }
      }
    }

    // --- Delete Videos ---
    final List<dynamic>? videos = data['videos'] as List<dynamic>?;
    if (videos != null) {
      for (final video in videos) {
        final videoUrl = video['videoUrl'] as String?;
        if (videoUrl != null && videoUrl.isNotEmpty) {
          try {
            if (!await deleteFileByUrl(videoUrl)) throw 'not deleted';
          } catch (e) {
            print('Failed to delete video $videoUrl: $e');
          }
        }

        // Also delete the thumbnail if it exists
        final thumbnailUrl = video['thumbnail'] as String?;
        if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
          try {
            if (!await deleteFileByUrl(thumbnailUrl)) throw 'not deleted';
          } catch (e) {
            print('Failed to delete video thumbnail $thumbnailUrl: $e');
          }
        }
      }
    }

    // --- Delete Audios ---
    final List<dynamic>? sounds = data['sounds'] as List<dynamic>?;
    if (sounds != null) {
      for (final sound in sounds) {
        final soundUrl = sound['soundUrl'] as String?;
        if (soundUrl != null && soundUrl.isNotEmpty) {
          try {
            if (!await deleteFileByUrl(soundUrl)) throw 'not deleted';
          } catch (e) {
            print('Failed to delete audio $soundUrl: $e');
          }
        }
      }
    }
  } catch (e) {
    print('Unexpected error while deleting media: $e');
  }
}
