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

class MediaPickerAndViewer extends StatefulWidget {
  final double width;
  final double height;

  const MediaPickerAndViewer({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  State<MediaPickerAndViewer> createState() => _MediaPickerAndViewerState();
}

class _MediaPickerAndViewerState extends State<MediaPickerAndViewer> {
  List<MediaFilePickerStruct> selectedFiles = [];

  void _updateSelection(List<MediaFilePickerStruct> files) {
    setState(() {
      // Create a new list reference to guarantee rebuild
      selectedFiles = List.from(files);
    });
  }

  void _handleOk() {
    Navigator.pop(context, selectedFiles);
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Column(
        children: [
          /// ================= TOP BAR =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Back
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),

                /// OK
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.tertiary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  onPressed: _handleOk,
                  child: const Text("OK"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          /// ================= TOP PREVIEW =================
          SizedBox(
            height: widget.height * 0.5,
            child: selectedFiles.isNotEmpty
                ? MediaPageView(
                    // 🔥 IMPORTANT: forces rebuild when selection changes
                    key: ValueKey(selectedFiles.length),
                    mediaFiles: selectedFiles,
                    width: widget.width,
                    height: widget.height * 0.5,
                  )
                : const Center(
                    child: Text(
                      "No media selected",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ),
          ),

          const SizedBox(height: 8),

          /// ================= GALLERY =================
          Expanded(
            child: GalleryListWidget(
              onSelectionChanged: _updateSelection,
            ),
          ),
        ],
      ),
    );
  }
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
