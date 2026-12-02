import '/backend/firebase_storage/storage.dart';
import '/backend/schema/structs/index.dart';
import '/components/chat/proposal/proposal_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'chat_annex_item_widget.dart' show ChatAnnexItemWidget;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ChatAnnexItemModel extends FlutterFlowModel<ChatAnnexItemWidget> {
  ///  State fields for stateful widgets in this component.

  bool isDataUploading_uploadDataMedia = false;
  FFUploadedFile uploadedLocalFile_uploadDataMedia =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataMedia = '';

  bool isDataUploading_uploadDataFile = false;
  FFUploadedFile uploadedLocalFile_uploadDataFile =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataFile = '';

  // Stores action output result for [Bottom Sheet - proposal] action in Row widget.
  ProposalStruct? uploadDataProposal;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
