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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Deletes all media files of a post from Firebase Storage.
/// Reads the post document, finds media URLs inside `images`, `videos`, `sounds`
/// and attempts to delete them from Storage.
/// Ignores missing/invalid files.
Future<void> deletePostMedia(DocumentReference post) async {
  final storage = FirebaseStorage.instance;

  try {
    final snapshot = await post.get();
    if (!snapshot.exists) {
      print("Post document does not exist.");
      return;
    }

    final data = snapshot.data() as Map<String, dynamic>? ?? {};

    // --- Delete Images ---
    final List<dynamic>? images = data['images'] as List<dynamic>?;
    if (images != null) {
      for (final image in images) {
        final imageUrl = image['imageUrl'] as String?;
        if (imageUrl != null && imageUrl.isNotEmpty) {
          try {
            await storage.refFromURL(imageUrl).delete();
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
            await storage.refFromURL(videoUrl).delete();
          } catch (e) {
            print('Failed to delete video $videoUrl: $e');
          }
        }

        // Also delete the thumbnail if it exists
        final thumbnailUrl = video['thumbnail'] as String?;
        if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
          try {
            await storage.refFromURL(thumbnailUrl).delete();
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
            await storage.refFromURL(soundUrl).delete();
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
