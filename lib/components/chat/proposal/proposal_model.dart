import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'dart:async';
import 'proposal_widget.dart' show ProposalWidget;
import 'package:flutter/material.dart';

class ProposalModel extends FlutterFlowModel<ProposalWidget> {
  ///  Local state fields for this component.

  AdvertisementRecord? proposalChosen;

  ProposalStruct? finalProposal;
  void updateFinalProposalStruct(Function(ProposalStruct) updateFn) {
    updateFn(finalProposal ??= ProposalStruct());
  }

  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Bottom Sheet - edit_proposal] action in Button widget.
  ProposalStruct? createdProposal;
  Completer<List<AdvertisementRecord>>? firestoreRequestCompleter;
  // State field(s) for CheckboxListTile widget.
  Map<AdvertisementRecord, bool> checkboxListTileValueMap = {};
  List<AdvertisementRecord> get checkboxListTileCheckedItems =>
      checkboxListTileValueMap.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}

  /// Additional helper methods.
  Future waitForFirestoreRequestCompleted({
    double minWait = 0,
    double maxWait = double.infinity,
  }) async {
    final stopwatch = Stopwatch()..start();
    while (true) {
      await Future.delayed(Duration(milliseconds: 50));
      final timeElapsed = stopwatch.elapsedMilliseconds;
      final requestComplete = firestoreRequestCompleter?.isCompleted ?? false;
      if (timeElapsed > maxWait || (requestComplete && timeElapsed > minWait)) {
        break;
      }
    }
  }
}
