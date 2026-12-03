import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'premium_post_widget.dart' show PremiumPostWidget;
import 'package:flutter/material.dart';

class PremiumPostModel extends FlutterFlowModel<PremiumPostWidget> {
  ///  Local state fields for this page.

  bool premiumSelected = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Stripe Payment] action in Button widget.
  String? paymentId;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
