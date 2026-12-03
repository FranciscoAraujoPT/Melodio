import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'chat_annex_item_widget.dart' show ChatAnnexItemWidget;
import 'package:flutter/material.dart';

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
