// Automatic FlutterFlow imports
import '/backend/backend.dart';
import 'index.dart'; // Imports other custom widgets
// Imports custom actions
// Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/backend/api/feed_api.dart';
import 'video_feed.dart';

/// The Discover video feed. Videos are ranked by the server for the person
/// watching (searches, likes, watch time, similar people, freshness...);
/// see server/src/feed/ranking.ts.
class MelodioVideoFeed extends StatelessWidget {
  const MelodioVideoFeed({
    super.key,
    this.width,
    this.height,
    this.filters,
    this.emptyStateBuilder,
  });

  final double? width;
  final double? height;
  final FeedFiltersStruct? filters;
  final Widget Function()? emptyStateBuilder;

  /// Changes when the search changes, so the feed starts over.
  String get _filtersKey => [
        ...?filters?.instruments.map((r) => r.path),
        '|',
        ...?filters?.styles.map((r) => r.path),
        '|${filters?.location}|${filters?.radiusKm}',
      ].join(',');

  Future<List<PostRecord>> _loadBatch(List<PostRecord> shown, int limit) =>
      loadFeed(
        filters: filters,
        exclude: shown.map((p) => p.reference.id),
        limit: limit,
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      child: VideoFeed(
        key: ValueKey(_filtersKey),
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
                        'Ainda não há vídeos.',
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
