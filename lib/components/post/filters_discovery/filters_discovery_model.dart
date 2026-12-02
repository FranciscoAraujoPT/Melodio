import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_autocomplete_options_list.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/place.dart';
import 'dart:io';
import 'dart:ui';
import 'filters_discovery_widget.dart' show FiltersDiscoveryWidget;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:text_search/text_search.dart';

class FiltersDiscoveryModel extends FlutterFlowModel<FiltersDiscoveryWidget> {
  ///  Local state fields for this component.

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

  LatLng? location;

  double radiusKm = 1000.0;

  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Backend Call - Read Document] action in filters_discovery widget.
  InstrumentsRecord? currentInstrument;
  // Stores action output result for [Backend Call - Read Document] action in filters_discovery widget.
  MusicStylesRecord? currentMusicStyle;
  // State field(s) for Intruments widget.
  final intrumentsKey = GlobalKey();
  FocusNode? intrumentsFocusNode;
  TextEditingController? intrumentsTextController;
  String? intrumentsSelectedOption;
  String? Function(BuildContext, String?)? intrumentsTextControllerValidator;
  List<InstrumentsRecord> simpleSearchResults1 = [];
  // State field(s) for MusicStyles widget.
  final musicStylesKey = GlobalKey();
  FocusNode? musicStylesFocusNode;
  TextEditingController? musicStylesTextController;
  String? musicStylesSelectedOption;
  String? Function(BuildContext, String?)? musicStylesTextControllerValidator;
  List<MusicStylesRecord> simpleSearchResults2 = [];
  // State field(s) for PlacePicker widget.
  FFPlace placePickerValue = FFPlace();
  // State field(s) for Slider widget.
  double? sliderValue;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    intrumentsFocusNode?.dispose();

    musicStylesFocusNode?.dispose();
  }
}
