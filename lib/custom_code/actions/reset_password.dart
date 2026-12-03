// Automatic FlutterFlow imports
// Imports other custom actions
// Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
import '/auth/api_auth/auth_util.dart';

/// Changes the signed-in user's password after confirming the old one.
/// [email] is kept for compatibility with the existing action call.
Future<bool> resetPassword(
  BuildContext context,
  String email,
  String oldPassword,
  String newPassword,
) async {
  if (!loggedIn) return false;
  return authManager.changePassword(
    currentPassword: oldPassword,
    newPassword: newPassword,
  );
}
