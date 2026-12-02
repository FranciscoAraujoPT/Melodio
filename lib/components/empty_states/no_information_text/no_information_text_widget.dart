import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'no_information_text_model.dart';
export 'no_information_text_model.dart';

class NoInformationTextWidget extends StatefulWidget {
  const NoInformationTextWidget({super.key});

  @override
  State<NoInformationTextWidget> createState() =>
      _NoInformationTextWidgetState();
}

class _NoInformationTextWidgetState extends State<NoInformationTextWidget> {
  late NoInformationTextModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NoInformationTextModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional(-1.0, 0.0),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
            valueOrDefault<double>(
              MediaQuery.sizeOf(context).width * 0.1,
              0.0,
            ),
            0.0,
            0.0,
            0.0),
        child: Text(
          'Sem Informação',
          style: FlutterFlowTheme.of(context).bodyMedium.override(
                fontFamily: 'Poppins',
                letterSpacing: 0.0,
              ),
        ),
      ),
    );
  }
}
