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

/// Set your widget name, define your parameter, and then add the boilerplate
/// code using the green button on the right!

import 'dart:io'; // For File
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart'; // For getTemporaryDirectory
import 'package:video_player/video_player.dart';

class MediaFromBytes extends StatefulWidget {
  const MediaFromBytes({
    Key? key,
    this.width,
    this.height,
    this.file, // back to FFUploadedFile
    this.borderRadius = 0.0,
  }) : super(key: key);

  final double? width;
  final double? height;
  final FFUploadedFile? file;
  final double borderRadius;

  @override
  _MediaFromBytesState createState() => _MediaFromBytesState();
}

class _MediaFromBytesState extends State<MediaFromBytes> {
  VideoPlayerController? _videoController;
  String? _tempVideoPath;

  bool get isVideo {
    if (widget.file?.name == null) return false;
    final name = widget.file!.name!.toLowerCase();
    return name.endsWith('.mp4') ||
        name.endsWith('.mov') ||
        name.endsWith('.avi') ||
        name.endsWith('.mkv') ||
        name.endsWith('.webm');
  }

  @override
  void initState() {
    super.initState();
    if (isVideo && widget.file?.bytes != null) {
      _initVideo(widget.file!.bytes!);
    }
  }

  Future<void> _initVideo(Uint8List bytes) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/${widget.file!.name}');
    await tempFile.writeAsBytes(bytes);

    _tempVideoPath = tempFile.path;
    _videoController = VideoPlayerController.file(tempFile)
      ..initialize().then((_) {
        setState(() {});
        _videoController?.setLooping(true);
        _videoController?.play();
      });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaWidget = widget.file?.bytes == null
        ? const SizedBox.shrink()
        : isVideo
            ? (_videoController != null &&
                    _videoController!.value.isInitialized)
                ? AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: VideoPlayer(_videoController!),
                  )
                : const Center(child: CircularProgressIndicator())
            : Image.memory(widget.file!.bytes!, fit: BoxFit.cover);

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        width: widget.width,
        child: mediaWidget,
      ),
    );
  }
}
