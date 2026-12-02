import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_video_player.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'user_media_post_view_model.dart';
export 'user_media_post_view_model.dart';

class UserMediaPostViewWidget extends StatefulWidget {
  const UserMediaPostViewWidget({
    super.key,
    required this.postDocument,
  });

  final PostRecord? postDocument;

  @override
  State<UserMediaPostViewWidget> createState() =>
      _UserMediaPostViewWidgetState();
}

class _UserMediaPostViewWidgetState extends State<UserMediaPostViewWidget> {
  late UserMediaPostViewModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UserMediaPostViewModel());

    // On component load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.mediaUrls = functions
          .getOrderedMediaPaths(widget!.postDocument!)
          .toList()
          .cast<String>();
      safeSetState(() {});
    });
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width * 1.0,
      height: double.infinity,
      decoration: BoxDecoration(),
      child: Builder(
        builder: (context) {
          if (_model.mediaUrls.length > 1) {
            return Builder(
              builder: (context) {
                final media = _model.mediaUrls.toList();

                return Container(
                  width: double.infinity,
                  height: 500.0,
                  child: Stack(
                    children: [
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 40.0),
                        child: PageView.builder(
                          controller: _model.pageViewController ??=
                              PageController(
                                  initialPage:
                                      max(0, min(0, media.length - 1))),
                          scrollDirection: Axis.horizontal,
                          itemCount: media.length,
                          itemBuilder: (context, mediaIndex) {
                            final mediaItem = media[mediaIndex];
                            return Builder(
                              builder: (context) {
                                if (functions.getMediaType(mediaItem) == 0) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8.0),
                                    child: Image.network(
                                      functions.stringToImagePath(mediaItem)!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Image.asset(
                                        'assets/images/error_image.png',
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                } else if (functions.getMediaType(mediaItem) ==
                                    1) {
                                  return FlutterFlowVideoPlayer(
                                    path:
                                        functions.stringToVideoPath(mediaItem)!,
                                    videoType: VideoType.network,
                                    width: double.infinity,
                                    height: double.infinity,
                                    aspectRatio: 1.0,
                                    autoPlay: true,
                                    looping: false,
                                    showControls: true,
                                    allowFullScreen: true,
                                    allowPlaybackSpeedMenu: true,
                                    pauseOnNavigate: false,
                                  );
                                } else {
                                  return Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      color: FlutterFlowTheme.of(context).error,
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional(0.0, 1.0),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 0.0, 0.0, 16.0),
                          child: smooth_page_indicator.SmoothPageIndicator(
                            controller: _model.pageViewController ??=
                                PageController(
                                    initialPage:
                                        max(0, min(0, media.length - 1))),
                            count: media.length,
                            axisDirection: Axis.horizontal,
                            onDotClicked: (i) async {
                              await _model.pageViewController!.animateToPage(
                                i,
                                duration: Duration(milliseconds: 500),
                                curve: Curves.ease,
                              );
                              safeSetState(() {});
                            },
                            effect: smooth_page_indicator.SlideEffect(
                              spacing: 8.0,
                              radius: 8.0,
                              dotWidth: 8.0,
                              dotHeight: 8.0,
                              dotColor: FlutterFlowTheme.of(context).accent1,
                              activeDotColor:
                                  FlutterFlowTheme.of(context).primary,
                              paintStyle: PaintingStyle.fill,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (_model.mediaUrls.length == 1) {
            return Builder(
              builder: (context) {
                if (functions
                        .getMediaType(_model.mediaUrls.firstOrNull!)
                        .toString() ==
                    '0') {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.network(
                      functions
                          .stringToImagePath(_model.mediaUrls.firstOrNull!)!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/error_image.png',
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                } else if (functions
                        .getMediaType(_model.mediaUrls.firstOrNull!)
                        .toString() ==
                    '1') {
                  return FlutterFlowVideoPlayer(
                    path: functions
                        .stringToVideoPath(_model.mediaUrls.firstOrNull!)!,
                    videoType: VideoType.network,
                    width: double.infinity,
                    height: double.infinity,
                    aspectRatio: 1.0,
                    autoPlay: true,
                    looping: false,
                    showControls: true,
                    allowFullScreen: true,
                    allowPlaybackSpeedMenu: true,
                    pauseOnNavigate: false,
                  );
                } else {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).error,
                    ),
                  );
                }
              },
            );
          } else {
            return Container(
              width: MediaQuery.sizeOf(context).width * 1.0,
              height: double.infinity,
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
              ),
              child: Text(
                'Sem media',
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: 'Poppins',
                      letterSpacing: 0.0,
                    ),
              ),
            );
          }
        },
      ),
    );
  }
}
