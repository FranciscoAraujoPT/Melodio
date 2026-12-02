import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_media_display.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_video_player.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/request_manager.dart';

import '/index.dart';
import 'chat_thread_update_widget.dart' show ChatThreadUpdateWidget;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ChatThreadUpdateModel extends FlutterFlowModel<ChatThreadUpdateWidget> {
  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Backend Call - Read Document] action in chat_threadUpdate widget.
  AdvertisementRecord? ad;
  // State field(s) for Description widget.
  FocusNode? descriptionFocusNode1;
  TextEditingController? descriptionTextController1;
  String? Function(BuildContext, String?)? descriptionTextController1Validator;
  // State field(s) for GoogleMap widget.
  LatLng? googleMapsCenter1;
  final googleMapsController1 = Completer<GoogleMapController>();
  // State field(s) for Date_Begin widget.
  FocusNode? dateBeginFocusNode1;
  TextEditingController? dateBeginTextController1;
  String? Function(BuildContext, String?)? dateBeginTextController1Validator;
  // State field(s) for Date_End widget.
  FocusNode? dateEndFocusNode1;
  TextEditingController? dateEndTextController1;
  String? Function(BuildContext, String?)? dateEndTextController1Validator;
  // State field(s) for Price widget.
  FocusNode? priceFocusNode1;
  TextEditingController? priceTextController1;
  String? Function(BuildContext, String?)? priceTextController1Validator;
  // State field(s) for Description widget.
  FocusNode? descriptionFocusNode2;
  TextEditingController? descriptionTextController2;
  String? Function(BuildContext, String?)? descriptionTextController2Validator;
  // State field(s) for GoogleMap widget.
  LatLng? googleMapsCenter2;
  final googleMapsController2 = Completer<GoogleMapController>();
  // State field(s) for Date_Begin widget.
  FocusNode? dateBeginFocusNode2;
  TextEditingController? dateBeginTextController2;
  String? Function(BuildContext, String?)? dateBeginTextController2Validator;
  // State field(s) for Date_End widget.
  FocusNode? dateEndFocusNode2;
  TextEditingController? dateEndTextController2;
  String? Function(BuildContext, String?)? dateEndTextController2Validator;
  // State field(s) for Price widget.
  FocusNode? priceFocusNode2;
  TextEditingController? priceTextController2;
  String? Function(BuildContext, String?)? priceTextController2Validator;

  /// Query cache managers for this widget.

  final _chatUserManager = FutureRequestManager<UserRecord>();
  Future<UserRecord> chatUser({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<UserRecord> Function() requestFn,
  }) =>
      _chatUserManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearChatUserCache() => _chatUserManager.clear();
  void clearChatUserCacheKey(String? uniqueKey) =>
      _chatUserManager.clearRequest(uniqueKey);

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    descriptionFocusNode1?.dispose();
    descriptionTextController1?.dispose();

    dateBeginFocusNode1?.dispose();
    dateBeginTextController1?.dispose();

    dateEndFocusNode1?.dispose();
    dateEndTextController1?.dispose();

    priceFocusNode1?.dispose();
    priceTextController1?.dispose();

    descriptionFocusNode2?.dispose();
    descriptionTextController2?.dispose();

    dateBeginFocusNode2?.dispose();
    dateBeginTextController2?.dispose();

    dateEndFocusNode2?.dispose();
    dateEndTextController2?.dispose();

    priceFocusNode2?.dispose();
    priceTextController2?.dispose();

    /// Dispose query cache managers for this widget.

    clearChatUserCache();
  }
}
