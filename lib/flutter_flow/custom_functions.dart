import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'lat_lng.dart';
import 'place.dart';
import 'uploaded_file.dart';
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/auth/firebase_auth/auth_util.dart';

String? getFirstMediaThumbnail(MediaStruct media) {
  /// --- IMAGES ---
  if (media.images != null && media.images.isNotEmpty) {
    // Try to find the image with order == 0, otherwise take the first one
    final image = media.images.firstWhere(
      (img) => img.order == 0,
      orElse: () => media.images.first,
    );
    return image.imageUrl;
  }

  /// --- VIDEOS ---
  if (media.videos != null && media.videos.isNotEmpty) {
    // Try to find the video with order == 0, otherwise take the first one
    final video = media.videos.firstWhere(
      (vid) => vid.order == 0,
      orElse: () => media.videos.first,
    );
    return video.thumbnail;
  }

  /// --- AUDIOS ---
  if (media.sounds != null && media.sounds.isNotEmpty) {
    // Try to find the audio with order == 0, otherwise take the first one
    final audio = media.sounds.firstWhere(
      (s) => s.order == 0,
      orElse: () => media.sounds.first,
    );
    // Placeholder image for audio
    return "assets/images/05.erudita.png";
  }

  /// Nothing found
  return null;
}

bool isFirstMediaVideo(MediaStruct media) {
  /// --- IMAGES ---
  if (media.images != null && media.images.isNotEmpty) {
    final hasOrder0 = media.images.any((img) => img.order == 0);
    if (hasOrder0) return false;
  }

  /// --- VIDEOS ---
  if (media.videos != null && media.videos.isNotEmpty) {
    final hasOrder0 = media.videos.any((vid) => vid.order == 0);
    if (hasOrder0) return true;
  }

  /// --- AUDIOS ---
  if (media.sounds != null && media.sounds.isNotEmpty) {
    final hasOrder0 = media.sounds.any((s) => s.order == 0);
    if (hasOrder0) return false;
  }

  /// Default
  return false;
}

int? getMediaPath(FFUploadedFile filePath) {
  final name = filePath.name ?? '';
  final lower = name.toLowerCase();

  // Images
  if (lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.webp')) {
    return 0;
  }

  // Videos
  if (lower.endsWith('.mp4') ||
      lower.endsWith('.mov') ||
      lower.endsWith('.avi') ||
      lower.endsWith('.mkv') ||
      lower.endsWith('.webm')) {
    return 1;
  }

  // Audios
  if (lower.endsWith('.mp3') ||
      lower.endsWith('.wav') ||
      lower.endsWith('.aac') ||
      lower.endsWith('.m4a') ||
      lower.endsWith('.ogg') ||
      lower.endsWith('.flac')) {
    return 2;
  }

  return null; // if not recognized
}

int? getMediaType(String filePath) {
  final lower = filePath.toLowerCase();

  // Remove query parameters if present
  final cleanPath = lower.split('?').first;

  // Images
  if (cleanPath.endsWith('.jpg') ||
      cleanPath.endsWith('.jpeg') ||
      cleanPath.endsWith('.png') ||
      cleanPath.endsWith('.gif') ||
      cleanPath.endsWith('.webp')) {
    return 0;
  }

  // Videos
  if (cleanPath.endsWith('.mp4') ||
      cleanPath.endsWith('.mov') ||
      cleanPath.endsWith('.avi') ||
      cleanPath.endsWith('.mkv') ||
      cleanPath.endsWith('.webm')) {
    return 1;
  }

  // Audios
  if (cleanPath.endsWith('.mp3') ||
      cleanPath.endsWith('.wav') ||
      cleanPath.endsWith('.aac') ||
      cleanPath.endsWith('.m4a') ||
      cleanPath.endsWith('.ogg') ||
      cleanPath.endsWith('.flac')) {
    return 2;
  }

  return null; // if not recognized
}

List<String> getOrderedMediaPaths(PostRecord post) {
  final media = post.mediaContent;
  final timeline = <MapEntry<int, String>>[];

  // --- IMAGES ---
  if (media.images != null && media.images.isNotEmpty) {
    for (var img in media.images) {
      if (img.order != null) {
        timeline.add(MapEntry(img.order, img.imageUrl));
      }
    }
  }

  // --- VIDEOS ---
  if (media.videos != null && media.videos.isNotEmpty) {
    for (var vid in media.videos) {
      if (vid.order != null) {
        timeline.add(MapEntry(vid.order, vid.videoUrl));
        // If you prefer using thumbnail instead of video path:
        // timeline.add(MapEntry(vid.order, vid.thumbnail));
      }
    }
  }

  // --- AUDIOS ---
  if (media.sounds != null && media.sounds.isNotEmpty) {
    for (var snd in media.sounds) {
      if (snd.order != null) {
        timeline.add(MapEntry(snd.order, snd.soundUrl));
        // Or always use a placeholder image:
        // timeline.add(MapEntry(snd.order, "assets/images/05.erudita.png"));
      }
    }
  }

  // Sort globally by order value
  timeline.sort((a, b) => a.key.compareTo(b.key));

  // Extract only paths
  return timeline.map((e) => e.value).toList();
}

String? stringToImagePath(String filePath) {
  final lower = filePath.toLowerCase();

  // Remove query parameters if present
  final cleanPath = lower.split('?').first;

  // Images
  if (cleanPath.endsWith('.jpg') ||
      cleanPath.endsWith('.jpeg') ||
      cleanPath.endsWith('.png') ||
      cleanPath.endsWith('.gif') ||
      cleanPath.endsWith('.webp')) {
    return filePath;
  }

  return null;
}

String? stringToVideoPath(String filePath) {
  final lower = filePath.toLowerCase();

  // Remove query parameters if present
  final cleanPath = lower.split('?').first;

  // Videos
  if (cleanPath.endsWith('.mp4') ||
      cleanPath.endsWith('.mov') ||
      cleanPath.endsWith('.avi') ||
      cleanPath.endsWith('.mkv') ||
      cleanPath.endsWith('.webm')) {
    return filePath;
  }

  return null;
}

String? stringToAudioPath(String filePath) {
  final lower = filePath.toLowerCase();

  // Remove query parameters if present
  final cleanPath = lower.split('?').first;

  // Audios
  if (cleanPath.endsWith('.mp3') ||
      cleanPath.endsWith('.wav') ||
      cleanPath.endsWith('.aac') ||
      cleanPath.endsWith('.m4a') ||
      cleanPath.endsWith('.ogg') ||
      cleanPath.endsWith('.flac')) {
    return filePath;
  }

  return null;
}

List<String> getVideosFromPostList(List<PostRecord> postList) {
  final timeline = <String>[];

  for (final post in postList) {
    final media = post.mediaContent;

    if (media.videos != null && media.videos.isNotEmpty) {
      for (final video in media.videos) {
        timeline.add(video.videoUrl);
      }
    }
  }

  return timeline;
}

List<DocumentReference> wrapInstrumentsRefInList(DocumentReference? ref) {
  if (ref == null) return [];
  return [ref];
}

List<DocumentReference> wrapMusicStylesRefInList(DocumentReference? ref) {
  if (ref == null) return [];
  return [ref];
}

DateTime addDaysToCurrent(int days) {
  return DateTime.now().add(Duration(days: days));
}
