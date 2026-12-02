// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:math';
import '/backend/api/firestore.dart';
import 'video_feed.dart';

class MelodioVideoFeed extends StatelessWidget {
  const MelodioVideoFeed({
    Key? key,
    this.width,
    this.height,
    this.filters,
    this.emptyStateBuilder,
  }) : super(key: key);

  final double? width;
  final double? height;
  final FeedFiltersStruct? filters;
  final Widget Function()? emptyStateBuilder;

  // Recency boost (decays over 24h)
  double _computeRecencyBoost(dynamic createdAt) {
    DateTime created;
    if (createdAt == null)
      created = DateTime.now();
    else if (createdAt is Timestamp)
      created = createdAt.toDate();
    else if (createdAt is DateTime)
      created = createdAt;
    else
      created = DateTime.now();

    final diffHours = DateTime.now().difference(created).inHours;
    return 10 / (1 + (diffHours / 24));
  }

  // Haversine distance (km)
  double _distanceKm(LatLng a, LatLng b) {
    const earthRadius = 6371;
    final dLat = (b.latitude - a.latitude) * (pi / 180);
    final dLon = (b.longitude - a.longitude) * (pi / 180);
    final lat1 = a.latitude * (pi / 180);
    final lat2 = b.latitude * (pi / 180);

    final haversine =
        pow(sin(dLat / 2), 2) + pow(sin(dLon / 2), 2) * cos(lat1) * cos(lat2);
    final c = 2 * atan2(sqrt(haversine), sqrt(1 - haversine));
    return earthRadius * c;
  }

  // Fetch creator location
  Future<LatLng?> _getPostCreatorLocation(DocumentReference? userRef) async {
    if (userRef == null) return null;
    final snap = await userRef.get();
    final data = snap.data() as Map<String, dynamic>?;

    if (data == null) return null;
    final locData = data['location'] as Map<String, dynamic>?;
    if (locData == null) return null;

    final latlngData = locData['latlng'];
    if (latlngData is GeoPoint) {
      return LatLng(latlngData.latitude, latlngData.longitude);
    }
    if (latlngData is Map) {
      return LatLng(
        (latlngData['lat'] as num).toDouble(),
        (latlngData['lng'] as num).toDouble(),
      );
    }
    return null;
  }

  // Load posts with filters
  Future<List<PostRecord>> _loadBatch(int offset, int limit) async {
    final firestore = FirebaseFirestore.instance;
    final snap = await firestore.collection('Post').get();
    final posts = snap.docs.map((d) => PostRecord.fromSnapshot(d)).toList();

    // Fetch creator locations if needed
    final Map<String, LatLng?> creatorLocations = {};
    if (filters?.location != null && filters?.radiusKm != null) {
      await Future.wait(posts.map((p) async {
        if (p.user != null) {
          creatorLocations[p.reference.id] =
              await _getPostCreatorLocation(p.user!);
        }
      }));
    }

// Apply strict filters
    final filtered = posts.where((p) {
      final videos = p.mediaContent?.videos ?? [];
      if (videos.isEmpty) return false;

      if (filters?.instruments?.isNotEmpty ?? false) {
        if (!(p.instruments ?? [])
            .any((i) => filters!.instruments!.contains(i))) return false;
      }
      if (filters?.styles?.isNotEmpty ?? false) {
        if (!(p.styles ?? []).any((s) => filters!.styles!.contains(s)))
          return false;
      }
      if (filters?.location != null && filters?.radiusKm != null) {
        final loc = creatorLocations[p.reference.id];
        if (loc == null) return false;
        if (_distanceKm(filters!.location!, loc) > filters!.radiusKm!)
          return false;
      }
      return true;
    }).toList();

    // Compute scores
    final Map<String, double> scores = {};
    for (final post in filtered) {
      final instruments = post.instruments ?? <DocumentReference>[];
      final styles = post.styles ?? <DocumentReference>[];
      final likes = post.likes ?? <DocumentReference>[];

      final overlapInst = instruments
          .where((i) => filters?.instruments?.any((f) => f.id == i.id) ?? false)
          .length;
      final overlapStyles = styles
          .where((s) => filters?.styles?.any((f) => f.id == s.id) ?? false)
          .length;

      final recencyBoost = _computeRecencyBoost(post.createdAt);
      scores[post.reference.id] = overlapInst * 2.0 +
          overlapStyles * 2.0 +
          likes.length * 0.5 +
          recencyBoost;
    }

    filtered.sort((a, b) =>
        (scores[b.reference.id] ?? 0).compareTo(scores[a.reference.id] ?? 0));

    return filtered.skip(offset).take(limit).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      child: VideoFeed(
        loadMoreVideos: _loadBatch,
        batchSize: 5,
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        emptyStateBuilder: emptyStateBuilder ??
            () => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.video_library,
                          size: 60, color: Colors.white54),
                      SizedBox(height: 16),
                      Text(
                        'No videos available',
                        style: TextStyle(color: Colors.white54, fontSize: 18),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
