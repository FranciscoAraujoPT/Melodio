import '/flutter_flow/flutter_flow_util.dart';
import 'change_profile_photo_widget.dart' show ChangeProfilePhotoWidget;
import 'package:flutter/material.dart';

class ChangeProfilePhotoModel
    extends FlutterFlowModel<ChangeProfilePhotoWidget> {
  ///  State fields for stateful widgets in this page.

  bool isDataUploading_newProfilePhoto = false;
  FFUploadedFile uploadedLocalFile_newProfilePhoto =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_newProfilePhoto = '';

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
