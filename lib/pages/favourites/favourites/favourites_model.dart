import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/schema/enums/enums.dart';
import '/components/empty_states/empty_state_no_favourites/empty_state_no_favourites_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'dart:async';
import 'favourites_widget.dart' show FavouritesWidget;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class FavouritesModel extends FlutterFlowModel<FavouritesWidget> {
  ///  Local state fields for this page.

  bool isMusician = true;

  List<DocumentReference> emptyIntrumentsList = [];
  void addToEmptyIntrumentsList(DocumentReference item) =>
      emptyIntrumentsList.add(item);
  void removeFromEmptyIntrumentsList(DocumentReference item) =>
      emptyIntrumentsList.remove(item);
  void removeAtIndexFromEmptyIntrumentsList(int index) =>
      emptyIntrumentsList.removeAt(index);
  void insertAtIndexInEmptyIntrumentsList(int index, DocumentReference item) =>
      emptyIntrumentsList.insert(index, item);
  void updateEmptyIntrumentsListAtIndex(
          int index, Function(DocumentReference) updateFn) =>
      emptyIntrumentsList[index] = updateFn(emptyIntrumentsList[index]);

  List<DocumentReference> emptyStylesList = [];
  void addToEmptyStylesList(DocumentReference item) =>
      emptyStylesList.add(item);
  void removeFromEmptyStylesList(DocumentReference item) =>
      emptyStylesList.remove(item);
  void removeAtIndexFromEmptyStylesList(int index) =>
      emptyStylesList.removeAt(index);
  void insertAtIndexInEmptyStylesList(int index, DocumentReference item) =>
      emptyStylesList.insert(index, item);
  void updateEmptyStylesListAtIndex(
          int index, Function(DocumentReference) updateFn) =>
      emptyStylesList[index] = updateFn(emptyStylesList[index]);

  ///  State fields for stateful widgets in this page.

  Completer<List<UserRecord>>? firestoreRequestCompleter1;
  Completer<List<UserRecord>>? firestoreRequestCompleter2;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}

  /// Additional helper methods.
  Future waitForFirestoreRequestCompleted1({
    double minWait = 0,
    double maxWait = double.infinity,
  }) async {
    final stopwatch = Stopwatch()..start();
    while (true) {
      await Future.delayed(Duration(milliseconds: 50));
      final timeElapsed = stopwatch.elapsedMilliseconds;
      final requestComplete = firestoreRequestCompleter1?.isCompleted ?? false;
      if (timeElapsed > maxWait || (requestComplete && timeElapsed > minWait)) {
        break;
      }
    }
  }

  Future waitForFirestoreRequestCompleted2({
    double minWait = 0,
    double maxWait = double.infinity,
  }) async {
    final stopwatch = Stopwatch()..start();
    while (true) {
      await Future.delayed(Duration(milliseconds: 50));
      final timeElapsed = stopwatch.elapsedMilliseconds;
      final requestComplete = firestoreRequestCompleter2?.isCompleted ?? false;
      if (timeElapsed > maxWait || (requestComplete && timeElapsed > minWait)) {
        break;
      }
    }
  }
}
