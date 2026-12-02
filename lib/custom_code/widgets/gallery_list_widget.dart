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

import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shimmer/shimmer.dart';

class GalleryListWidget extends StatefulWidget {
  const GalleryListWidget({
    super.key,
    required this.onSelectionChanged,
  });

  final void Function(List<MediaFilePickerStruct> mediaFiles)
      onSelectionChanged;

  @override
  State<GalleryListWidget> createState() => _GalleryListWidgetState();
}

class _GalleryListWidgetState extends State<GalleryListWidget>
    with AutomaticKeepAliveClientMixin {
  final List<MediaFilePickerStruct> mediaItems = [];
  final List<MediaFilePickerStruct> selectedItems = [];

  bool isLoadingInitial = false;
  final int pageSize = 70;

  @override
  void initState() {
    super.initState();

    if (!kIsWeb) {
      _loadInitialAssets();
    }
  }

  /// ================= MOBILE LOAD =================
  Future<void> _loadInitialAssets() async {
    setState(() => isLoadingInitial = true);

    final permission = await PhotoManager.requestPermissionExtend();
    if (!permission.isAuth) {
      setState(() => isLoadingInitial = false);
      return;
    }

    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      filterOption: FilterOptionGroup(
        orders: [OrderOption(type: OrderOptionType.createDate, asc: false)],
      ),
    );

    if (paths.isEmpty) {
      setState(() => isLoadingInitial = false);
      return;
    }

    final assets = await paths.first.getAssetListPaged(
      page: 0,
      size: pageSize,
    );

    final List<MediaFilePickerStruct> loaded = [];

    for (final e in assets) {
      final file = await e.originFile;
      if (file == null) continue;

      final bytes = await file.readAsBytes();

      loaded.add(
        MediaFilePickerStruct(
          filename: e.title ?? e.id,
          bytesList: bytes.toList(),
          duration: null,
          type: MediaType.Image,
          position: MediaPositionStruct(
            offsetX: 0,
            offsetY: 0,
            scale: 1,
          ),
        ),
      );
    }

    setState(() {
      mediaItems.addAll(loaded);
      isLoadingInitial = false;
    });
  }

  /// ================= WEB PICK =================
  Future<void> _pickWebMedia() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.media,
      withData: true,
    );

    if (result == null) return;

    final List<MediaFilePickerStruct> loaded = [];

    for (final e in result.files) {
      if (e.bytes == null) continue;

      loaded.add(
        MediaFilePickerStruct(
          filename: e.name,
          bytesList: e.bytes!.toList(),
          duration: null,
          type: MediaType.Image,
          position: MediaPositionStruct(
            offsetX: 0,
            offsetY: 0,
            scale: 1,
          ),
        ),
      );
    }

    setState(() {
      mediaItems.addAll(loaded);
    });
  }

  /// ================= SELECTION =================
  void _toggleSelection(MediaFilePickerStruct item) {
    setState(() {
      if (selectedItems.contains(item)) {
        selectedItems.remove(item);
      } else {
        selectedItems.add(item);
      }
    });

    widget.onSelectionChanged(List.from(selectedItems));
  }

  /// ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Column(
      children: [
        if (kIsWeb)
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: _pickWebMedia,
              child: const Text("Carregar conteúdo"),
            ),
          ),
        Expanded(
          child: isLoadingInitial
              ? _buildShimmer()
              : GridView.builder(
                  itemCount: mediaItems.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 2,
                    mainAxisSpacing: 2,
                  ),
                  itemBuilder: (context, index) {
                    final item = mediaItems[index];
                    final selectionIndex = selectedItems.indexOf(item);

                    return GestureDetector(
                      onTap: () => _toggleSelection(item),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.memory(
                              Uint8List.fromList(item.bytesList),
                              fit: BoxFit.cover,
                            ),
                          ),

                          /// Dark overlay
                          if (selectionIndex != -1)
                            Positioned.fill(
                              child: Container(
                                color: Colors.black38,
                              ),
                            ),

                          /// Selection number
                          if (selectionIndex != -1)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor:
                                    Theme.of(context).colorScheme.secondary,
                                child: Text(
                                  '${selectionIndex + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildShimmer() {
    return GridView.builder(
      itemCount: pageSize,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade800,
        highlightColor: Colors.grey.shade600,
        child: Container(color: Colors.black),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
