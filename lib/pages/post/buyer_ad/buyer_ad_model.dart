import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import 'buyer_ad_widget.dart' show BuyerAdWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class BuyerAdModel extends FlutterFlowModel<BuyerAdWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for Description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // State field(s) for GoogleMap widget.
  LatLng? googleMapsCenter;
  final googleMapsController = Completer<GoogleMapController>();
  // State field(s) for Date_Begin widget.
  FocusNode? dateBeginFocusNode;
  TextEditingController? dateBeginTextController;
  String? Function(BuildContext, String?)? dateBeginTextControllerValidator;
  // State field(s) for Date_End widget.
  FocusNode? dateEndFocusNode;
  TextEditingController? dateEndTextController;
  String? Function(BuildContext, String?)? dateEndTextControllerValidator;
  // State field(s) for Price widget.
  FocusNode? priceFocusNode;
  TextEditingController? priceTextController;
  String? Function(BuildContext, String?)? priceTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    dateBeginFocusNode?.dispose();
    dateBeginTextController?.dispose();

    dateEndFocusNode?.dispose();
    dateEndTextController?.dispose();

    priceFocusNode?.dispose();
    priceTextController?.dispose();
  }
}
