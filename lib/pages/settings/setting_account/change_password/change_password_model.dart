import '/flutter_flow/flutter_flow_util.dart';
import 'change_password_widget.dart' show ChangePasswordWidget;
import 'package:flutter/material.dart';

class ChangePasswordModel extends FlutterFlowModel<ChangePasswordWidget> {
  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for OldPassword widget.
  late FocusNode oldPasswordPasswordVisibilityFocusNode;
  FocusNode? oldPasswordFocusNode;
  TextEditingController? oldPasswordTextController;
  late bool oldPasswordVisibility;
  String? Function(BuildContext, String?)? oldPasswordTextControllerValidator;
  String? _oldPasswordTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Por favor, introduz a password atual.';
    }

    return null;
  }

  // State field(s) for NewPassword widget.
  late FocusNode newPasswordPasswordVisibilityFocusNode;
  FocusNode? newPasswordFocusNode;
  TextEditingController? newPasswordTextController;
  late bool newPasswordVisibility;
  String? Function(BuildContext, String?)? newPasswordTextControllerValidator;
  String? _newPasswordTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Por favor, introduz a nova password.';
    }

    return null;
  }

  // State field(s) for RepetedPassword widget.
  late FocusNode repetedPasswordPasswordVisibilityFocusNode;
  FocusNode? repetedPasswordFocusNode;
  TextEditingController? repetedPasswordTextController;
  late bool repetedPasswordVisibility;
  String? Function(BuildContext, String?)?
      repetedPasswordTextControllerValidator;
  String? _repetedPasswordTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Por favor, repete a password.';
    }

    return null;
  }

  // Stores action output result for [Custom Action - resetPassword] action in Button widget.
  bool? result;

  @override
  void initState(BuildContext context) {
    oldPasswordPasswordVisibilityFocusNode = FocusNode();
    oldPasswordVisibility = false;
    oldPasswordTextControllerValidator = _oldPasswordTextControllerValidator;
    newPasswordPasswordVisibilityFocusNode = FocusNode();
    newPasswordVisibility = false;
    newPasswordTextControllerValidator = _newPasswordTextControllerValidator;
    repetedPasswordPasswordVisibilityFocusNode = FocusNode();
    repetedPasswordVisibility = false;
    repetedPasswordTextControllerValidator =
        _repetedPasswordTextControllerValidator;
  }

  @override
  void dispose() {
    oldPasswordFocusNode?.dispose();
    oldPasswordTextController?.dispose();
    oldPasswordPasswordVisibilityFocusNode.dispose();
    newPasswordFocusNode?.dispose();
    newPasswordTextController?.dispose();
    newPasswordPasswordVisibilityFocusNode.dispose();
    repetedPasswordFocusNode?.dispose();
    repetedPasswordTextController?.dispose();
    repetedPasswordPasswordVisibilityFocusNode.dispose();
  }
}
