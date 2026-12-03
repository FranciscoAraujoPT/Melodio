import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'dart:async';
import 'favourites_widget.dart' show FavouritesWidget;
import 'package:flutter/material.dart';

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
