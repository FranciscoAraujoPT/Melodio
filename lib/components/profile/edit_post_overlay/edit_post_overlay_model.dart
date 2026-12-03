import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'edit_post_overlay_widget.dart' show EditPostOverlayWidget;
import 'package:flutter/material.dart';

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
