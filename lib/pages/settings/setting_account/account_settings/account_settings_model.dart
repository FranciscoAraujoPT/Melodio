import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'account_settings_widget.dart' show AccountSettingsWidget;
import 'package:flutter/material.dart';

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
