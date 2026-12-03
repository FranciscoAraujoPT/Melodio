import '/backend/backend.dart';
import '/components/post/user_media_post_view/user_media_post_view_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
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
            // Posts have no location of their own: show the author's city
            // (the label used to be printed with nothing after it).
            if (widget.postDocument?.user != null)
              FutureBuilder<UserRecord>(
                future: UserRecord.getDocumentOnce(widget.postDocument!.user!),
                builder: (context, snapshot) {
                  final city = snapshot.data?.location.city ?? '';
                  if (city.isEmpty) return const SizedBox(height: 8.0);
                  return Text(
                    'Localização: $city',
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily: 'Poppins',
                          fontSize: 16.0,
                          letterSpacing: 0.0,
                        ),
                  );
                },
              ),
            Expanded(
              child: wrapWithModel(
                model: _model.userMediaPostViewModel,
                updateCallback: () => safeSetState(() {}),
                child: UserMediaPostViewWidget(
                  postDocument: widget.postDocument!,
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
                    widget.postDocument?.title,
                    'Erro',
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
                    widget.postDocument?.songName,
                    'Erro',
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
