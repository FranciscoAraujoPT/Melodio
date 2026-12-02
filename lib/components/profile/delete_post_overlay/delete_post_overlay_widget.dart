import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'delete_post_overlay_model.dart';
export 'delete_post_overlay_model.dart';

class DeletePostOverlayWidget extends StatefulWidget {
  const DeletePostOverlayWidget({
    super.key,
    bool? isAds,
    this.postRef,
    this.asRef,
  }) : this.isAds = isAds ?? false;

  final bool isAds;
  final DocumentReference? postRef;
  final DocumentReference? asRef;

  @override
  State<DeletePostOverlayWidget> createState() =>
      _DeletePostOverlayWidgetState();
}

class _DeletePostOverlayWidgetState extends State<DeletePostOverlayWidget> {
  late DeletePostOverlayModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DeletePostOverlayModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional(0.0, 0.0),
      child: Container(
        width: MediaQuery.sizeOf(context).width * 0.6,
        height: MediaQuery.sizeOf(context).height * 0.35,
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              width: MediaQuery.sizeOf(context).width * 0.5,
              decoration: BoxDecoration(),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.025,
                      0.0,
                    ),
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.01,
                      0.0,
                    )),
                child: Text(
                  'Queres eliminar\nesta publicação?',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Poppins',
                        color: FlutterFlowTheme.of(context).primary,
                        fontSize: 16.0,
                        letterSpacing: 0.0,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            Container(
              width: MediaQuery.sizeOf(context).width * 0.45,
              decoration: BoxDecoration(),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    0.0,
                    0.0,
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.025,
                      0.0,
                    )),
                child: Text(
                  'Esta ação é irreversível. Não vais conseguir recuperar este conteúdo',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Poppins',
                        color: FlutterFlowTheme.of(context).primary,
                        fontSize: 13.0,
                        letterSpacing: 0.0,
                      ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Divider(
                    height: 2.0,
                    thickness: 2.0,
                    color: Color(0xFF8DC6BF),
                  ),
                  FFButtonWidget(
                    onPressed: () async {
                      if (widget!.isAds == true) {
                        _model.buyer = await queryBuyerRecordOnce(
                          parent: currentUserReference,
                          singleRecord: true,
                        ).then((s) => s.firstOrNull);

                        await _model.buyer!.reference.update({
                          ...mapToFirestore(
                            {
                              'advertisements':
                                  FieldValue.arrayRemove([widget!.asRef]),
                            },
                          ),
                        });
                        await widget!.asRef!.delete();
                      } else {
                        _model.artist = await queryArtistRecordOnce(
                          parent: currentUserReference,
                          singleRecord: true,
                        ).then((s) => s.firstOrNull);
                        await actions.deletePostMedia(
                          widget!.postRef!,
                        );

                        await _model.artist!.reference.update({
                          ...mapToFirestore(
                            {
                              'posts':
                                  FieldValue.arrayRemove([widget!.postRef]),
                            },
                          ),
                        });
                        await widget!.postRef!.delete();
                      }

                      Navigator.pop(context, true);

                      safeSetState(() {});
                    },
                    text: 'Eliminar',
                    options: FFButtonOptions(
                      width: MediaQuery.sizeOf(context).width * 0.6,
                      height: 50.0,
                      padding:
                          EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
                      iconPadding:
                          EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                      color: FlutterFlowTheme.of(context).primaryBackground,
                      textStyle:
                          FlutterFlowTheme.of(context).titleSmall.override(
                                fontFamily: 'Poppins',
                                color: FlutterFlowTheme.of(context).tertiary,
                                letterSpacing: 0.0,
                              ),
                      elevation: 0.0,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  Divider(
                    height: 2.0,
                    thickness: 2.0,
                    color: Color(0xFF8DC6BF),
                  ),
                  FFButtonWidget(
                    onPressed: () async {
                      Navigator.pop(context, false);
                    },
                    text: 'Cancelar',
                    options: FFButtonOptions(
                      width: MediaQuery.sizeOf(context).width * 0.6,
                      height: 50.0,
                      padding:
                          EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
                      iconPadding:
                          EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                      color: FlutterFlowTheme.of(context).primaryBackground,
                      textStyle:
                          FlutterFlowTheme.of(context).titleSmall.override(
                                fontFamily: 'Poppins',
                                color: FlutterFlowTheme.of(context).primary,
                                letterSpacing: 0.0,
                              ),
                      elevation: 0.0,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
