// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:cloud_firestore/cloud_firestore.dart';

class InstrumentNamesText extends StatelessWidget {
  final List<DocumentReference> instrumentRefs;
  final double width;
  final double height;
  final double fontSize;
  final Color fontColor;

  const InstrumentNamesText({
    Key? key,
    required this.instrumentRefs,
    this.width = double.infinity,
    this.height = 40,
    this.fontSize = 14,
    this.fontColor = Colors.black,
  }) : super(key: key);

  Future<String> _getInstrumentNamesString() async {
    if (instrumentRefs.isEmpty) return 'Sem informação';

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

    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: FutureBuilder<String>(
        future: _getInstrumentNamesString(),
        builder: (context, snapshot) {
          final textStyle = TextStyle(
            fontSize: fontSize,
            color: fontColor,
          );

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Carregando...",
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: textStyle,
              ),
            );
          } else if (snapshot.hasError) {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Erro carregando o nome dos instrumentos.",
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: textStyle,
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.trim().isEmpty) {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Sem informação",
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: textStyle,
              ),
            );
          } else {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                snapshot.data!,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: textStyle,
              ),
            );
          }
        },
      ),
    );
  }
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
