import '/backend/backend.dart';
import '/components/post/user_media_post_view/user_media_post_view_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'user_post_view_model.dart';
export 'user_post_view_model.dart';

class UserPostViewWidget extends StatefulWidget {
  const UserPostViewWidget({
    super.key,
    required this.postDocument,
  });

  final PostRecord? postDocument;

  @override
  State<UserPostViewWidget> createState() => _UserPostViewWidgetState();
}

class _UserPostViewWidgetState extends State<UserPostViewWidget> {
  late UserPostViewModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UserPostViewModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width * 1.0,
      height: MediaQuery.sizeOf(context).height * 1.0,
      constraints: BoxConstraints(
        minHeight: 400.0,
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      decoration: BoxDecoration(),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
            0.0,
            valueOrDefault<double>(
              MediaQuery.sizeOf(context).height * 0.05,
              0.0,
            ),
            0.0,
            valueOrDefault<double>(
              MediaQuery.sizeOf(context).height * 0.05,
              0.0,
            )),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(
              'Localização: ',
              style: FlutterFlowTheme.of(context).bodyMedium.override(
                    fontFamily: 'Poppins',
                    fontSize: 16.0,
                    letterSpacing: 0.0,
                  ),
            ),
            Expanded(
              child: wrapWithModel(
                model: _model.userMediaPostViewModel,
                updateCallback: () => safeSetState(() {}),
                child: UserMediaPostViewWidget(
                  postDocument: widget!.postDocument!,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional(-1.0, 0.0),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).width * 0.1,
                      0.0,
                    ),
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.01,
                      0.0,
                    ),
                    0.0,
                    0.0),
                child: Text(
                  'Evento: ${valueOrDefault<String>(
                    widget!.postDocument?.title,
                    'Error',
                  )}',
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Poppins',
                        fontSize: 16.0,
                        letterSpacing: 0.0,
                      ),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional(-1.0, 0.0),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).width * 0.1,
                      0.0,
                    ),
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.01,
                      0.0,
                    ),
                    0.0,
                    0.0),
                child: Text(
                  'Música: ${valueOrDefault<String>(
                    widget!.postDocument?.songName,
                    'Error',
                  )}',
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Poppins',
                        fontSize: 16.0,
                        letterSpacing: 0.0,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
