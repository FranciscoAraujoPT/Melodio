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
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

Future<List<FFUploadedFile>> getOrderedMediaFilesFromFirebase(
    DocumentReference post) async {
  final combined = <Map<String, dynamic>>[];

  // Get Firestore document data
  final snapshot = await post.get();
  if (!snapshot.exists) {
    print("Post does not exist.");
    return [];
  }

  final data = snapshot.data() as Map<String, dynamic>? ?? {};
  final mediaContent = data['mediaContent'] as Map<String, dynamic>? ?? {};

  // --- Collect images ---
  final imagesList = (mediaContent['images'] as List?) ?? [];
  for (var img in imagesList) {
    final image = img as Map<String, dynamic>? ?? {};
    combined.add({
      'url': image['imageUrl'] as String? ?? '',
      'order': image['order'] as int? ?? 0,
      'type': 'image',
    });
  }

  // --- Collect videos ---
  final videosList = (mediaContent['videos'] as List?) ?? [];
  for (var vid in videosList) {
    final video = vid as Map<String, dynamic>? ?? {};
    combined.add({
      'url': video['videoUrl'] as String? ?? '',
      'order': video['order'] as int? ?? 0,
      'type': 'video',
      'thumbnail': video['thumbnail'] as String? ?? '',
    });
  }

  // --- Collect audios ---
  final soundsList = (mediaContent['sounds'] as List?) ?? [];
  for (var snd in soundsList) {
    final sound = snd as Map<String, dynamic>? ?? {};
    combined.add({
      'url': sound['soundUrl'] as String? ?? '',
      'order': sound['order'] as int? ?? 0,
      'type': 'audio',
    });
  }

  // --- Sort all by order ---
  combined.sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

  // --- Download and build FFUploadedFile list ---
  final List<FFUploadedFile> out = [];

  for (var i = 0; i < combined.length; i++) {
    final url = combined[i]['url'] as String;
    try {
      final resp = await http.get(Uri.parse(url));
      final String name = Uri.parse(url).pathSegments.isNotEmpty
          ? Uri.parse(url).pathSegments.last.split('?').first
          : 'file_$i';

      if (resp.statusCode == 200) {
        final Uint8List bytes = resp.bodyBytes;
        out.add(FFUploadedFile(name: name, bytes: bytes));
      } else {
        out.add(FFUploadedFile(name: name));
      }
    } catch (e) {
      final String name = Uri.parse(url).pathSegments.isNotEmpty
          ? Uri.parse(url).pathSegments.last.split('?').first
          : 'file_$i';
      out.add(FFUploadedFile(name: name));
    }
  }

  return out;
}
