// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
// Imports other custom widgets
// Imports custom actions
// Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '/flutter_flow/flutter_flow_video_player.dart';
import '/pages/account/profile/profile_widget.dart';

class VideoFeed extends StatefulWidget {
  final Future<List<PostRecord>> Function(int offset, int limit) loadMoreVideos;
  final Widget Function()? emptyStateBuilder;
  final double? width;
  final double? height;
  final int batchSize;

  const VideoFeed({
    super.key,
    required this.loadMoreVideos,
    this.emptyStateBuilder,
    this.width,
    this.height,
    this.batchSize = 5,
  });

  @override
  _VideoFeedState createState() => _VideoFeedState();
}

class _VideoFeedState extends State<VideoFeed> {
  final PageController _pageController = PageController();
  final Map<int, BetterPlayerController> _controllers = {};
  final Map<int, bool> _loadingStates = {};
  final List<PostRecord> _posts = [];
  bool _isLoading = false;
  int _loadedCount = 0;

  // Caches
  final Map<String, UserRecord> _userCache = {};
  final Map<String, InstrumentsRecord> _instrumentCache = {};
  final Map<String, MusicStylesRecord> _styleCache = {};

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  @override
  void dispose() {
    _controllers.forEach((_, c) => c.dispose());
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final newPosts =
        await widget.loadMoreVideos(_loadedCount, widget.batchSize);
    setState(() {
      _posts.addAll(newPosts);
      _loadedCount += newPosts.length;
      _isLoading = false;
    });

    if (_posts.isNotEmpty) {
      _initController(0, _posts[0]);
      _playController(0);
    }
    if (_posts.length > 1) _initController(1, _posts[1]);
  }

  void _initController(int index, PostRecord post) {
    if (index < 0 || index >= _posts.length) return;
    // better_player has no web support (videos stayed black): the web build
    // uses FlutterFlowVideoPlayer instead, which needs no controller here.
    if (kIsWeb) {
      _loadingStates[index] = false;
      return;
    }
    if (_controllers[index] != null) return;

    final videoList = post.mediaContent.videos ?? [];
    if (videoList.isEmpty) return;

    final video = videoList.firstWhere(
      (v) => v.order == 0,
      orElse: () => videoList.first,
    );

    final controller = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: index == 0,
        looping: true,
        fit: BoxFit.cover,
        controlsConfiguration: const BetterPlayerControlsConfiguration(
          showControls: false,
        ),
      ),
      betterPlayerDataSource: BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        video.videoUrl,
        cacheConfiguration: const BetterPlayerCacheConfiguration(
          useCache: true,
          maxCacheSize: 200 * 1024 * 1024,
          maxCacheFileSize: 50 * 1024 * 1024,
        ),
      ),
    )..addEventsListener((event) {
        if (event.betterPlayerEventType == BetterPlayerEventType.initialized ||
            event.betterPlayerEventType == BetterPlayerEventType.play) {
          setState(() => _loadingStates[index] = false);
        }
        if (event.betterPlayerEventType == BetterPlayerEventType.exception) {
          setState(() => _loadingStates[index] = true);
        }
      });

    _controllers[index] = controller;
    _loadingStates[index] = true;
  }

  void _playController(int index) {
    _controllers.forEach((i, controller) {
      if (i == index) {
        controller.play();
      } else {
        controller.pause();
      }
    });
  }

  void _disposeController(int index) {
    if (_controllers.containsKey(index)) {
      _controllers[index]!.dispose();
      _controllers.remove(index);
      _loadingStates.remove(index);
    }
  }

  Future<UserRecord?> _getUser(PostRecord post) async {
    final userRef = post.user;
    if (userRef == null) return null;
    final userId = userRef.id;
    if (_userCache.containsKey(userId)) return _userCache[userId];

    final doc = await userRef.get();
    if (!doc.exists) return null;
    final user = UserRecord.fromSnapshot(doc);
    _userCache[userId] = user;
    return user;
  }

  Future<List<String>> _getInstruments(PostRecord post) async {
    final instrumentsRefs = post.instruments;
    final List<String> names = [];

    for (final ref in instrumentsRefs) {
      final id = ref.id;
      if (_instrumentCache.containsKey(id)) {
        names.add(_instrumentCache[id]!.name);
      } else {
        final doc = await ref.get();
        if (doc.exists) {
          final instrument = InstrumentsRecord.fromSnapshot(doc);
          _instrumentCache[id] = instrument;
          names.add(instrument.name);
        }
      }
    }
    return names;
  }

  Future<List<String>> _getStyles(PostRecord post) async {
    final stylesRefs = post.styles;
    final List<String> names = [];

    for (final ref in stylesRefs) {
      final id = ref.id;
      if (_styleCache.containsKey(id)) {
        names.add(_styleCache[id]!.name);
      } else {
        final doc = await ref.get();
        if (doc.exists) {
          final style = MusicStylesRecord.fromSnapshot(doc);
          _styleCache[id] = style;
          names.add(style.name);
        }
      }
    }
    return names;
  }

  @override
  Widget build(BuildContext context) {
    if (_posts.isEmpty) {
      return widget.emptyStateBuilder?.call() ??
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.video_library, size: 60, color: Colors.white54),
                SizedBox(height: 16),
                Text(
                  'Ainda não há vídeos.',
                  style: TextStyle(color: Colors.white54, fontSize: 18),
                ),
              ],
            ),
          );
    }

    final screenWidth = widget.width ?? MediaQuery.of(context).size.width;
    final screenHeight = widget.height ?? MediaQuery.of(context).size.height;

    return SizedBox(
      width: screenWidth,
      height: screenHeight,
      child: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _posts.length + 1,
        onPageChanged: (index) {
          if (index < _posts.length - 1) {
            _initController(index + 1, _posts[index + 1]);
          }
          _playController(index);
          _disposeController(index - 2);
          if (index >= _posts.length - 2) _loadMore();
        },
        itemBuilder: (context, index) {
          if (index == _posts.length) {
            return _isLoading
                ? const Center(child: CircularProgressIndicator())
                : const SizedBox();
          }

          final post = _posts[index];
          final controller = _controllers[index];
          if (controller == null && !kIsWeb) {
            return const Center(child: CircularProgressIndicator());
          }

          final video = post.mediaContent.videos.firstWhere(
            (v) => v.order == 0,
            orElse: () => post.mediaContent.videos.first,
          );
          final pos = video.position ??
              MediaPositionStruct(offsetX: 0, offsetY: 0, scale: 1.0);
          final isLoading = _loadingStates[index] ?? true;

          // Calculate padding based on screen dimensions
          final verticalPadding = screenHeight * 0.095;
          final horizontalPadding = screenWidth * 0.1;

          return Stack(
            children: [
              // Video occupies a defined area, respecting position, rounded corners, and padding
              Center(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: screenHeight * 0.02,
                    bottom: screenHeight * 0.075,
                    left: screenWidth * 0.05,
                    right: screenWidth * 0.05,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25), // rounded corners
                    child: Container(
                      width: screenWidth - horizontalPadding,
                      height: screenHeight - verticalPadding,
                      color: Colors.black,
                      child: ClipRect(
                        child: Transform.translate(
                          offset: Offset(
                            -pos.offsetX * (screenWidth - horizontalPadding),
                            -pos.offsetY * (screenHeight - verticalPadding),
                          ),
                          child: Transform.scale(
                            scale: pos.scale,
                            child: SizedBox(
                              width: screenWidth - horizontalPadding,
                              height: screenHeight - verticalPadding,
                              child: kIsWeb
                                  ? FlutterFlowVideoPlayer(
                                      key: ValueKey('player_$index'),
                                      path: video.videoUrl,
                                      autoPlay: true,
                                      looping: true,
                                      showControls: false,
                                      allowFullScreen: false,
                                    )
                                  : BetterPlayer(
                                      controller: controller!,
                                      key: ValueKey("player_$index"),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Loading indicator
              if (isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),

              // Bottom-left overlay: user info
              Positioned(
                left: screenWidth * 0.1,
                bottom: screenHeight * 0.1,
                child: FutureBuilder<UserRecord?>(
                  future: _getUser(post),
                  builder: (context, userSnapshot) {
                    if (!userSnapshot.hasData) return const SizedBox();
                    final user = userSnapshot.data!;
                    return FutureBuilder<List<List<String>>>(
                      future: Future.wait(
                          [_getInstruments(post), _getStyles(post)]),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox();
                        final lists = snapshot.data!;
                        final instruments = lists[0];
                        final styles = lists[1];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${user.displayName} • ${user.location.city ?? ''}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                        offset: Offset(1.5, 1.5),
                                        blurRadius: 2,
                                        color: Colors.black87)
                                  ],
                                )),
                            if (instruments.isNotEmpty)
                              Text('Instrumento: ${instruments.join(', ')}',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16)),
                            if (styles.isNotEmpty)
                              Text('Estilo: ${styles.join(', ')}',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16)),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),

              // Top-right button
              Positioned(
                top: screenHeight * 0.04,
                right: screenWidth * 0.1,
                child: FutureBuilder<UserRecord?>(
                  future: _getUser(post),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    return SizedBox(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              FlutterFlowTheme.of(context).tertiary,
                        ),
                        onPressed: () {
                          if (post.user != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ProfileWidget(userRef: post.user!),
                              ),
                            );
                          }
                        },
                        child: const Text('ver perfil',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            )),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
