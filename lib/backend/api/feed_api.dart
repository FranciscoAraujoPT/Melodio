import 'dart:async';

import '/backend/api/api_client.dart';
import '/backend/api/firestore.dart';
import '/backend/schema/post_record.dart';
import '/backend/schema/structs/feed_filters_struct.dart';

/// The ranked video feed (server: POST /v1/feed). Ranking uses what the
/// person searched, liked, watched and opened; see server/src/feed/ranking.ts.
Future<List<PostRecord>> loadFeed({
  FeedFiltersStruct? filters,
  required Iterable<String> exclude,
  int limit = 5,
}) async {
  final f = filters;
  final json = await ApiClient.instance.request('POST', '/v1/feed', body: {
    'filters': {
      if (f != null && f.instruments.isNotEmpty)
        'instruments': f.instruments.map((r) => r.path).toList(),
      if (f != null && f.styles.isNotEmpty)
        'styles': f.styles.map((r) => r.path).toList(),
      if (f?.location != null && (f?.radiusKm ?? 0) > 0) ...{
        'location': {'lat': f!.location!.latitude, 'lng': f.location!.longitude},
        'radiusKm': f.radiusKm,
      },
    },
    'exclude': exclude.toList(),
    'limit': limit,
  }) as Map<String, dynamic>;
  return (json['docs'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map((d) => PostRecord.fromSnapshot(documentSnapshotFromApi(d)))
      .toList();
}

/// What the person does in the feed, sent in small batches.
class FeedEvents {
  FeedEvents._();
  static final instance = FeedEvents._();

  final List<Map<String, dynamic>> _pending = [];
  Timer? _timer;

  /// A video was on screen for [watched] ([length] when the player knows it).
  void watch(String postId, Duration watched, [Duration? length]) {
    _add({
      'kind': 'watch',
      'post': postId,
      'watchMs': watched.inMilliseconds,
      if (length != null && length > Duration.zero) 'durationMs': length.inMilliseconds,
    });
  }

  /// The creator's profile was opened from this video.
  void profile(String postId) => _add({'kind': 'profile', 'post': postId});

  void _add(Map<String, dynamic> event) {
    _pending.add(event);
    if (_pending.length >= 10) {
      flush();
    } else {
      _timer ??= Timer(const Duration(seconds: 10), flush);
    }
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    if (_pending.isEmpty) return;
    final batch = List<Map<String, dynamic>>.of(_pending);
    _pending.clear();
    try {
      await ApiClient.instance.request('POST', '/v1/feed/events', body: {'events': batch});
    } catch (_) {
      // Ranking signals are best effort: never bother the user with them.
    }
  }
}
