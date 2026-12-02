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
Future<String> getInstrumentNamesString(
    List<DocumentReference> instrumentRefs) async {
  if (instrumentRefs.isEmpty) return ' ';

  final firestore = FirebaseFirestore.instance;
  final List<String> names = [];

  for (final ref in instrumentRefs) {
    final doc = await ref.get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final name = data['name'] as String?;
      if (name != null && name.isNotEmpty) {
        names.add(name);
      }
    }
  }

  return names.join(', '); // automatically avoids trailing comma
}
