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

import '/components/post/custom_gallery_picker/custom_gallery_picker_widget.dart'
    as component;

/// Custom Action to show a bottom sheet and return selected files
/// [builder] is a function that returns the widget to show in the bottom sheet
Future<List<MediaFilePickerStruct>> pickMediaAction(
  BuildContext context,
  int? maxFiles,
) async {
  final result = await showModalBottomSheet<List<MediaFilePickerStruct>>(
    context: context,
    isScrollControlled: true, // allow full height
    backgroundColor: Colors.transparent,
    enableDrag: false,
    builder: (_) {
      return SizedBox(
        height: MediaQuery.of(context).size.height, // full screen
        width: MediaQuery.of(context).size.width,
        child: component.CustomGalleryPickerWidget(),
      );
    },
  );

  if (result == null) return [];
  if (maxFiles != null && result.length > maxFiles) {
    return result.sublist(0, maxFiles);
  }
  return result;
}

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
