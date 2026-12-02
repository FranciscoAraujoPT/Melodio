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

/// Assuming you already have a PostRecord model
class CustomIndexedListView extends StatefulWidget {
  const CustomIndexedListView({
    super.key,
    this.width,
    this.height,
    required this.items,
    required this.itemBuilder,
    required this.initialIndex,
  });

  final double? width;
  final double? height;
  final List<PostRecord> items;
  final Widget Function(PostRecord post) itemBuilder;
  final int initialIndex;

  @override
  State<CustomIndexedListView> createState() => _CustomIndexedListViewState();
}

class _CustomIndexedListViewState extends State<CustomIndexedListView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _pageController = PageController(
      initialPage: widget.initialIndex.clamp(
        0,
        widget.items.isNotEmpty ? widget.items.length - 1 : 0,
      ),
    );
  }

  @override
  void didUpdateWidget(CustomIndexedListView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If initialIndex changes, jump to the correct page
    if (oldWidget.initialIndex != widget.initialIndex) {
      final safeIndex = widget.initialIndex.clamp(
        0,
        widget.items.isNotEmpty ? widget.items.length - 1 : 0,
      );

      _pageController.jumpToPage(safeIndex);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.items.length,
        itemBuilder: (context, index) {
          final post = widget.items[index];
          return widget.itemBuilder(post);
        },
      ),
    );
  }
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
