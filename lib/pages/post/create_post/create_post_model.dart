import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_autocomplete_options_list.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'create_post_widget.dart' show CreatePostWidget;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:text_search/text_search.dart';

class CreatePostModel extends FlutterFlowModel<CreatePostWidget> {
  ///  Local state fields for this page.

  List<FFUploadedFile> media = [];
  void addToMedia(FFUploadedFile item) => media.add(item);
  void removeFromMedia(FFUploadedFile item) => media.remove(item);
  void removeAtIndexFromMedia(int index) => media.removeAt(index);
  void insertAtIndexInMedia(int index, FFUploadedFile item) =>
      media.insert(index, item);
  void updateMediaAtIndex(int index, Function(FFUploadedFile) updateFn) =>
      media[index] = updateFn(media[index]);

  int mediaIndex = 0;

  List<MusicStylesRecord> musicStylesList = [];
  void addToMusicStylesList(MusicStylesRecord item) =>
      musicStylesList.add(item);
  void removeFromMusicStylesList(MusicStylesRecord item) =>
      musicStylesList.remove(item);
  void removeAtIndexFromMusicStylesList(int index) =>
      musicStylesList.removeAt(index);
  void insertAtIndexInMusicStylesList(int index, MusicStylesRecord item) =>
      musicStylesList.insert(index, item);
  void updateMusicStylesListAtIndex(
          int index, Function(MusicStylesRecord) updateFn) =>
      musicStylesList[index] = updateFn(musicStylesList[index]);

  List<InstrumentsRecord> instrumentsList = [];
  void addToInstrumentsList(InstrumentsRecord item) =>
      instrumentsList.add(item);
  void removeFromInstrumentsList(InstrumentsRecord item) =>
      instrumentsList.remove(item);
  void removeAtIndexFromInstrumentsList(int index) =>
      instrumentsList.removeAt(index);
  void insertAtIndexInInstrumentsList(int index, InstrumentsRecord item) =>
      instrumentsList.insert(index, item);
  void updateInstrumentsListAtIndex(
          int index, Function(InstrumentsRecord) updateFn) =>
      instrumentsList[index] = updateFn(instrumentsList[index]);

  MediaStruct? mediaContent;
  void updateMediaContentStruct(Function(MediaStruct) updateFn) {
    updateFn(mediaContent ??= MediaStruct());
  }

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // Stores action output result for [Custom Action - getOrderedMediaFilesFromFirebase] action in CreatePost widget.
  List<FFUploadedFile>? downloadMedia;
  // Stores action output result for [Backend Call - Read Document] action in CreatePost widget.
  PostRecord? postDocument;
  // Stores action output result for [Backend Call - Read Document] action in CreatePost widget.
  InstrumentsRecord? instrumentDocument;
  // Stores action output result for [Backend Call - Read Document] action in CreatePost widget.
  MusicStylesRecord? musicStylesDocument;
  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController;
  int carouselCurrentIndex = 1;

  // Stores action output result for [Custom Action - pickMediaAction] action in Button widget.
  List<MediaFilePickerStruct>? pickedMedia;
  // Stores action output result for [Custom Action - convertMediaFilesToFFUploadedFilesAction] action in Button widget.
  List<FFUploadedFile>? mediaFilesOutput;
  // State field(s) for Title widget.
  FocusNode? titleFocusNode;
  TextEditingController? titleTextController;
  String? Function(BuildContext, String?)? titleTextControllerValidator;
  String? _titleTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Diz nos que evento foi este.';
    }

    return null;
  }

  // State field(s) for Song widget.
  FocusNode? songFocusNode;
  TextEditingController? songTextController;
  String? Function(BuildContext, String?)? songTextControllerValidator;
  String? _songTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Diz nos qual é esta música.';
    }

    return null;
  }

  // State field(s) for MusicStyles widget.
  final musicStylesKey = GlobalKey();
  FocusNode? musicStylesFocusNode;
  TextEditingController? musicStylesTextController;
  String? musicStylesSelectedOption;
  String? Function(BuildContext, String?)? musicStylesTextControllerValidator;
  List<MusicStylesRecord> simpleSearchResults1 = [];
  // State field(s) for Intruments widget.
  final intrumentsKey = GlobalKey();
  FocusNode? intrumentsFocusNode;
  TextEditingController? intrumentsTextController;
  String? intrumentsSelectedOption;
  String? Function(BuildContext, String?)? intrumentsTextControllerValidator;
  List<InstrumentsRecord> simpleSearchResults2 = [];
  bool isDataUploading_cloudMedia = false;
  FFUploadedFile uploadedLocalFile_cloudMedia =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_cloudMedia = '';

  // Stores action output result for [Custom Action - generateVideoThumbnail] action in Button widget.
  String? thumbnail;
  // Stores action output result for [Firestore Query - Query a collection] action in Button widget.
  ArtistRecord? artist;
  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  PostRecord? newPost;

  @override
  void initState(BuildContext context) {
    titleTextControllerValidator = _titleTextControllerValidator;
    songTextControllerValidator = _songTextControllerValidator;
  }

  @override
  void dispose() {
    titleFocusNode?.dispose();
    titleTextController?.dispose();

    songFocusNode?.dispose();
    songTextController?.dispose();

    musicStylesFocusNode?.dispose();

    intrumentsFocusNode?.dispose();
  }
}
