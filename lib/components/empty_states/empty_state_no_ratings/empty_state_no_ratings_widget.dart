import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'empty_state_no_ratings_model.dart';
export 'empty_state_no_ratings_model.dart';

class EmptyStateNoRatingsWidget extends StatefulWidget {
  const EmptyStateNoRatingsWidget({
    super.key,
    required this.userRef,
  });

  final DocumentReference? userRef;

  @override
  State<EmptyStateNoRatingsWidget> createState() =>
      _EmptyStateNoRatingsWidgetState();
}

class _EmptyStateNoRatingsWidgetState extends State<EmptyStateNoRatingsWidget> {
  late EmptyStateNoRatingsModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EmptyStateNoRatingsModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional(0.0, -1.0),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
            0.0,
            valueOrDefault<double>(
              MediaQuery.sizeOf(context).height * 0.05,
              0.0,
            ),
            0.0,
            valueOrDefault<double>(
              MediaQuery.sizeOf(context).height * 0.1,
              0.0,
            )),
        child: Container(
          width: MediaQuery.sizeOf(context).width * 1.0,
          height: double.infinity,
          decoration: BoxDecoration(),
          alignment: AlignmentDirectional(0.0, 0.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.asset(
                    'assets/images/no-reviews-yet.png',
                    width: MediaQuery.sizeOf(context).width * 0.3,
                    height: MediaQuery.sizeOf(context).height * 0.15,
                    fit: BoxFit.contain,
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                      0.0,
                      0.0,
                      0.0,
                      valueOrDefault<double>(
                        MediaQuery.sizeOf(context).height * 0.01,
                        0.0,
                      )),
                  child: Text(
                    'SEM AVALIAÇÕES',
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily: 'Poppins',
                          fontSize: 18.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (widget!.userRef == currentUserReference)
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.3,
                    child: Divider(
                      thickness: 2.0,
                      color: FlutterFlowTheme.of(context).primary,
                    ),
                  ),
                if (widget!.userRef == currentUserReference)
                  Container(
                    width: MediaQuery.sizeOf(context).width * 0.4,
                    decoration: BoxDecoration(),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          0.0,
                          valueOrDefault<double>(
                            MediaQuery.sizeOf(context).height * 0.01,
                            0.0,
                          ),
                          0.0,
                          0.0),
                      child: Text(
                        'Calma! Ainda estás a começar, em breve terás muitas avaliações.',
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily: 'Poppins',
                              letterSpacing: 0.0,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
