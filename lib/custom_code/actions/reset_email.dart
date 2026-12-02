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

import 'package:firebase_auth/firebase_auth.dart';

Future<bool> resetEmail(
  String newEmail,
  String oldEmail,
  String password,
) async {
  final auth = FirebaseAuth.instance;
  final user = auth.currentUser;

  if (user == null) {
    // No logged-in user
    return false;
  }

  try {
    // Reauthenticate
    final credential = EmailAuthProvider.credential(
      email: oldEmail,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);

    // Send a verification link to the new address; the email is only
    // changed once the user confirms it (updateEmail was removed in
    // firebase_auth 5+).
    await user.verifyBeforeUpdateEmail(newEmail);

    return true;
  } on FirebaseAuthException catch (e) {
    return false;
  }
}
