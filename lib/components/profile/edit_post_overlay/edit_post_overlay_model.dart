import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/profile/delete_post_overlay/delete_post_overlay_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'edit_post_overlay_widget.dart' show EditPostOverlayWidget;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditPostOverlayModel extends FlutterFlowModel<EditPostOverlayWidget> {
  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Firestore Query - Query a collection] action in Row widget.
  BuyerRecord? buyerPost;
  // Stores action output result for [Firestore Query - Query a collection] action in Row widget.
  ArtistRecord? artistPost;
  // Stores action output result for [Bottom Sheet - delete_post_overlay] action in Row widget.
  bool? dismiss;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
