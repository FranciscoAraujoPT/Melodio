import '/flutter_flow/flutter_flow_util.dart';
import 'user_media_post_view_widget.dart' show UserMediaPostViewWidget;
import 'package:flutter/material.dart';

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
