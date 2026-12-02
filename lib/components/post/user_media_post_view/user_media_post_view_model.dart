import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_video_player.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'user_media_post_view_widget.dart' show UserMediaPostViewWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class UserMediaPostViewModel extends FlutterFlowModel<UserMediaPostViewWidget> {
  ///  Local state fields for this component.

  List<String> mediaUrls = [];
  void addToMediaUrls(String item) => mediaUrls.add(item);
  void removeFromMediaUrls(String item) => mediaUrls.remove(item);
  void removeAtIndexFromMediaUrls(int index) => mediaUrls.removeAt(index);
  void insertAtIndexInMediaUrls(int index, String item) =>
      mediaUrls.insert(index, item);
  void updateMediaUrlsAtIndex(int index, Function(String) updateFn) =>
      mediaUrls[index] = updateFn(mediaUrls[index]);

  ///  State fields for stateful widgets in this component.

  // State field(s) for PageView widget.
  PageController? pageViewController;

  int get pageViewCurrentIndex => pageViewController != null &&
          pageViewController!.hasClients &&
          pageViewController!.page != null
      ? pageViewController!.page!.round()
      : 0;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
