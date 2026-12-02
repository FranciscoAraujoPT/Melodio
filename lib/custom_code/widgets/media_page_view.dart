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
import 'package:better_player_plus/better_player_plus.dart';

class MediaPageView extends StatefulWidget {
  final List<MediaFilePickerStruct> mediaFiles;
  final double? width;
  final double? height;

  const MediaPageView({
    Key? key,
    required this.mediaFiles,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  State<MediaPageView> createState() => _MediaPageViewState();
}

class _MediaPageViewState extends State<MediaPageView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  Offset _startingFocalPoint = Offset.zero;
  Offset _previousOffset = Offset.zero;
  double _previousScale = 1.0;

  late List<BetterPlayerController?> _videoControllers;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(covariant MediaPageView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.mediaFiles != widget.mediaFiles) {
      _disposeControllers();
      _initializeControllers();

      if (_currentPage >= widget.mediaFiles.length) {
        _currentPage = 0;
        _pageController.jumpToPage(0);
      }

      setState(() {});
    }
  }

  void _initializeControllers() {
    _videoControllers = List.generate(widget.mediaFiles.length, (_) => null);
  }

  void _disposeControllers() {
    for (final c in _videoControllers) {
      c?.dispose();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final containerSize = widget.width != null
        ? Size(widget.width!, widget.height ?? widget.width!)
        : Size(
            MediaQuery.of(context).size.width,
            MediaQuery.of(context).size.width,
          );

    final cropRect = Rect.fromCenter(
      center: containerSize.center(Offset.zero),
      width: containerSize.width * 0.8,
      height: containerSize.width * 0.8 * 4 / 3,
    );

    final bool showArrows = widget.mediaFiles.length > 1;

    return SizedBox(
      width: containerSize.width,
      height: containerSize.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          /// PAGE VIEW
          PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.mediaFiles.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final file = widget.mediaFiles[index];
              Widget media;

              switch (file.type) {
                case MediaType.Image:
                  media = Image.memory(
                    Uint8List.fromList(file.bytesList),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                  );
                  break;

                case MediaType.Video:
                  if (_videoControllers[index] == null) {
                    _videoControllers[index] = BetterPlayerController(
                      const BetterPlayerConfiguration(
                        autoPlay: true,
                        looping: false,
                        fit: BoxFit.cover,
                      ),
                      betterPlayerDataSource: BetterPlayerDataSource(
                        file.filename.startsWith("http")
                            ? BetterPlayerDataSourceType.network
                            : BetterPlayerDataSourceType.file,
                        file.filename,
                      ),
                    );
                  }

                  media = BetterPlayer(
                    controller: _videoControllers[index]!,
                  );
                  break;

                case MediaType.Audio:
                  media = const Center(
                    child: Icon(Icons.audiotrack, size: 100),
                  );
                  break;

                default:
                  media = const Center(
                    child: Icon(Icons.help_outline, size: 100),
                  );
              }

              return ClipRect(
                child: StatefulBuilder(
                  builder: (context, localSetState) {
                    return GestureDetector(
                      onScaleStart: (details) {
                        _startingFocalPoint = details.focalPoint;
                        _previousOffset = Offset(
                          file.position.offsetX,
                          file.position.offsetY,
                        );
                        _previousScale = file.position.scale;
                      },
                      onScaleUpdate: (details) {
                        localSetState(() {
                          file.position.scale =
                              (_previousScale * details.scale).clamp(1.0, 4.0);

                          file.position.offsetX = _previousOffset.dx +
                              (details.focalPoint.dx - _startingFocalPoint.dx);

                          file.position.offsetY = _previousOffset.dy +
                              (details.focalPoint.dy - _startingFocalPoint.dy);
                        });
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            child: Transform.translate(
                              offset: Offset(
                                file.position.offsetX,
                                file.position.offsetY,
                              ),
                              child: Transform.scale(
                                scale: file.position.scale,
                                child: media,
                              ),
                            ),
                          ),
                          IgnorePointer(
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: containerSize,
                                painter: CropOverlayPainter(cropRect: cropRect),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),

          /// BACK BUTTON
          if (showArrows && _currentPage > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: _buildNavButton(
                icon: Icons.arrow_back,
                onTap: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),

          /// FORWARD BUTTON
          if (showArrows && _currentPage < widget.mediaFiles.length - 1)
            Align(
              alignment: Alignment.centerRight,
              child: _buildNavButton(
                icon: Icons.arrow_forward,
                onTap: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.black, size: 24),
        onPressed: onTap,
      ),
    );
  }
}

class CropOverlayPainter extends CustomPainter {
  final Rect cropRect;

  CropOverlayPainter({required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.6);

    final outer = Path()..addRect(Offset.zero & size);
    final inner = Path()..addRect(cropRect);

    final cutout = Path.combine(PathOperation.difference, outer, inner);

    canvas.drawPath(cutout, overlayPaint);

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 1;

    final thirdW = cropRect.width / 3;
    final thirdH = cropRect.height / 3;

    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(cropRect.left + thirdW * i, cropRect.top),
        Offset(cropRect.left + thirdW * i, cropRect.bottom),
        gridPaint,
      );

      canvas.drawLine(
        Offset(cropRect.left, cropRect.top + thirdH * i),
        Offset(cropRect.right, cropRect.top + thirdH * i),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CropOverlayPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect;
  }
}

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
