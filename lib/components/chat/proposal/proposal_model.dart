import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/components/chat/edit_proposal/edit_proposal_widget.dart';
import '/components/empty_states/empty_state_no_users/empty_state_no_users_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'proposal_widget.dart' show ProposalWidget;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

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
