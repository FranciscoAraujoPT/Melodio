import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/components/settings/delete_account/delete_account_widget.dart';
import '/components/settings/log_out/log_out_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'account_settings_widget.dart' show AccountSettingsWidget;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AccountSettingsModel extends FlutterFlowModel<AccountSettingsWidget> {
  ///  Local state fields for this page.

  String? id;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (Account)] action in Container widget.
  ApiCallResponse? accountCreated;
  // Stores action output result for [Backend Call - API (createAccountLink)] action in Container widget.
  ApiCallResponse? createAccountLink;
  // Stores action output result for [Backend Call - API (createAccountLink)] action in Container widget.
  ApiCallResponse? createAccountLink2;
  // State field(s) for Switch widget.
  bool? switchValue1;
  // State field(s) for Switch widget.
  bool? switchValue2;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
