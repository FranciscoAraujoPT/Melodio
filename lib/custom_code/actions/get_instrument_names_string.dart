// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
// Imports other custom actions
// Imports custom functions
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
