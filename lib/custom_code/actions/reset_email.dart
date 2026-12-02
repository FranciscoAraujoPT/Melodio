// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!

import '/auth/api_auth/auth_util.dart';

/// Changes the signed-in user's email after confirming their password.
/// [oldEmail] is kept for compatibility with the existing action call.
Future<bool> resetEmail(
  String newEmail,
  String oldEmail,
  String password,
) async {
  if (!loggedIn) return false;
  return authManager.changeEmail(password: password, newEmail: newEmail);
}
