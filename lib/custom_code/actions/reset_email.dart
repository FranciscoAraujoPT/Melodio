// Automatic FlutterFlow imports
// Imports other custom actions
// Imports custom functions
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
