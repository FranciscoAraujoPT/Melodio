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

Future<bool> resetPassword(
  BuildContext context,
  String email,
  String oldPassword,
  String newPassword,
) async {
  final FirebaseAuth auth = FirebaseAuth.instance;
  User? user = auth.currentUser;

  try {
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: oldPassword,
    );
    await user?.reauthenticateWithCredential(credential);
    await user?.updatePassword(newPassword);
    return true;
  } on FirebaseAuthException catch (e) {
    return false;
  }
}
