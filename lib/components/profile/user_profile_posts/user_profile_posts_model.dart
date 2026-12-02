import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/empty_states/empty_state_no_posts/empty_state_no_posts_widget.dart';
import '/components/post/user_post_view_list/user_post_view_list_widget.dart';
import '/components/profile/edit_post_overlay/edit_post_overlay_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'user_profile_posts_widget.dart' show UserProfilePostsWidget;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class UserProfilePostsModel extends FlutterFlowModel<UserProfilePostsWidget> {
  ///  Local state fields for this component.

  bool postViewFlag = false;

  int postIndex = 0;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
