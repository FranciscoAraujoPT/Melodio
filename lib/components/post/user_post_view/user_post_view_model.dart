import '/backend/backend.dart';
import '/components/post/user_media_post_view/user_media_post_view_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'user_post_view_widget.dart' show UserPostViewWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class UserPostViewModel extends FlutterFlowModel<UserPostViewWidget> {
  ///  State fields for stateful widgets in this component.

  // Model for user_media_post_view component.
  late UserMediaPostViewModel userMediaPostViewModel;

  @override
  void initState(BuildContext context) {
    userMediaPostViewModel =
        createModel(context, () => UserMediaPostViewModel());
  }

  @override
  void dispose() {
    userMediaPostViewModel.dispose();
  }
}
