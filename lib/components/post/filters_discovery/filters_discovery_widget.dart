import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_autocomplete_options_list.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/place.dart';
import 'dart:io';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:text_search/text_search.dart';
import 'filters_discovery_model.dart';
export 'filters_discovery_model.dart';

class FiltersDiscoveryWidget extends StatefulWidget {
  const FiltersDiscoveryWidget({
    super.key,
    this.filters,
  });

  final FeedFiltersStruct? filters;

  @override
  State<FiltersDiscoveryWidget> createState() => _FiltersDiscoveryWidgetState();
}

class _FiltersDiscoveryWidgetState extends State<FiltersDiscoveryWidget> {
  late FiltersDiscoveryModel _model;

  bool intrumentsFocusListenerRegistered = false;
  bool musicStylesFocusListenerRegistered = false;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => FiltersDiscoveryModel());

    // On component load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (widget!.filters != null) {
        await Future.wait([
          Future(() async {
            for (int loop1Index = 0; loop1Index >= 0; loop1Index++) {
              final loop$1Items = widget!.filters?.instruments;
              if (loop$1Items == null || loop1Index >= loop$1Items.length)
                break;
              final currentLoop1Item = loop$1Items[loop1Index];
              _model.currentInstrument =
                  await InstrumentsRecord.getDocumentOnce(currentLoop1Item);
              _model.addToInstrumentsList(_model.currentInstrument!);
              safeSetState(() {});
            }
          }),
          Future(() async {
            for (int loop2Index = 0; loop2Index >= 0; loop2Index++) {
              final loop$2Items = widget!.filters?.styles;
              if (loop$2Items == null || loop2Index >= loop$2Items.length)
                break;
              final currentLoop2Item = loop$2Items[loop2Index];
              _model.currentMusicStyle =
                  await MusicStylesRecord.getDocumentOnce(currentLoop2Item);
              _model.addToMusicStylesList(_model.currentMusicStyle!);
              safeSetState(() {});
            }
          }),
          Future(() async {
            if (widget!.filters?.location != null) {
              _model.location = widget!.filters?.location;
              safeSetState(() {});
            } else {
              if (currentUserDocument?.location != null) {
                _model.location = currentUserDocument?.location?.latlng;
                safeSetState(() {});
              }
            }
          }),
          Future(() async {
            if (widget!.filters?.radiusKm != null) {
              _model.radiusKm = valueOrDefault<double>(
                widget!.filters?.radiusKm,
                0.0,
              );
              safeSetState(() {});
            }
          }),
        ]);
      } else {
        return;
      }
    });

    _model.intrumentsTextController ??= TextEditingController();

    _model.musicStylesTextController ??= TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: MediaQuery.sizeOf(context).width * 1.0,
        height: MediaQuery.sizeOf(context).height * 1.0,
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
        ),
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
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).width * 0.05,
                      0.0,
                    ),
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).width * 0.05,
                      0.0,
                    ),
                    0.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FlutterFlowIconButton(
                      borderRadius: 8.0,
                      buttonSize: 60.0,
                      icon: Icon(
                        Icons.close,
                        color: FlutterFlowTheme.of(context).primary,
                        size: 30.0,
                      ),
                      onPressed: () async {
                        Navigator.pop(context);
                      },
                    ),
                    InkWell(
                      splashColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () async {
                        _model.instrumentsList = [];
                        _model.musicStylesList = [];
                        _model.location = currentUserDocument?.location?.latlng;
                        _model.radiusKm = 1000.0;
                        safeSetState(() {});
                        safeSetState(() {
                          _model.sliderValue = 1000.0;
                        });
                      },
                      child: Text(
                        'LIMPAR FILTROS',
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily: 'Poppins',
                              letterSpacing: 0.0,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    0.0,
                    0.0,
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.05,
                      0.0,
                    )),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          0.0,
                          0.0,
                          valueOrDefault<double>(
                            MediaQuery.sizeOf(context).width * 0.01,
                            0.0,
                          ),
                          0.0),
                      child: Text(
                        'Filtros',
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily: 'Poppins',
                              color: FlutterFlowTheme.of(context).tertiary,
                              fontSize: 22.0,
                              letterSpacing: 0.0,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Icon(
                      Icons.tune_rounded,
                      color: FlutterFlowTheme.of(context).tertiary,
                      size: 26.0,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            0.0,
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).height * 0.05,
                              0.0,
                            )),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Align(
                              alignment: AlignmentDirectional(0.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0,
                                    0.0,
                                    0.0,
                                    valueOrDefault<double>(
                                      MediaQuery.sizeOf(context).height * 0.02,
                                      0.0,
                                    )),
                                child: Text(
                                  'Escolhe o instrumento',
                                  textAlign: TextAlign.start,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Poppins',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional(-1.0, 0.0),
                              child: FutureBuilder<List<InstrumentsRecord>>(
                                future: queryInstrumentsRecordOnce(),
                                builder: (context, snapshot) {
                                  // Customize what your widget looks like when it's loading.
                                  if (!snapshot.hasData) {
                                    return Center(
                                      child: SizedBox(
                                        width: 50.0,
                                        height: 50.0,
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            FlutterFlowTheme.of(context)
                                                .primary,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  List<InstrumentsRecord>
                                      intrumentsInstrumentsRecordList =
                                      snapshot.data!;

                                  return Container(
                                    width:
                                        MediaQuery.sizeOf(context).width * 0.8,
                                    child: Autocomplete<String>(
                                      initialValue: TextEditingValue(),
                                      optionsBuilder: (textEditingValue) {
                                        if (textEditingValue.text == '') {
                                          return const Iterable<String>.empty();
                                        }
                                        return intrumentsInstrumentsRecordList
                                            .map((e) => e.name)
                                            .toList()
                                            .where((option) {
                                          final lowercaseOption =
                                              option.toLowerCase();
                                          return lowercaseOption.contains(
                                              textEditingValue.text
                                                  .toLowerCase());
                                        });
                                      },
                                      optionsViewBuilder:
                                          (context, onSelected, options) {
                                        return AutocompleteOptionsList(
                                          textFieldKey: _model.intrumentsKey,
                                          textController:
                                              _model.intrumentsTextController!,
                                          options: options.toList(),
                                          onSelected: onSelected,
                                          textStyle: TextStyle(),
                                          textHighlightStyle: TextStyle(),
                                          elevation: 4.0,
                                          optionBackgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground,
                                          optionHighlightColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          maxHeight: MediaQuery.sizeOf(context)
                                                  .height *
                                              0.8,
                                        );
                                      },
                                      onSelected: (String selection) {
                                        safeSetState(() =>
                                            _model.intrumentsSelectedOption =
                                                selection);
                                        FocusScope.of(context).unfocus();
                                      },
                                      fieldViewBuilder: (
                                        context,
                                        textEditingController,
                                        focusNode,
                                        onEditingComplete,
                                      ) {
                                        _model.intrumentsFocusNode = focusNode;
                                        if (!intrumentsFocusListenerRegistered) {
                                          intrumentsFocusListenerRegistered =
                                              true;
                                          _model.intrumentsFocusNode!
                                              .addListener(
                                            () async {
                                              if ((_model.intrumentsTextController
                                                          .text ==
                                                      _model
                                                          .intrumentsSelectedOption) &&
                                                  (_model.intrumentsTextController
                                                              .text !=
                                                          null &&
                                                      _model.intrumentsTextController
                                                              .text !=
                                                          '')) {
                                                safeSetState(() {
                                                  _model.simpleSearchResults1 =
                                                      TextSearch(
                                                    intrumentsInstrumentsRecordList
                                                        .map(
                                                          (record) =>
                                                              TextSearchItem
                                                                  .fromTerms(
                                                                      record, [
                                                            record.name!
                                                          ]),
                                                        )
                                                        .toList(),
                                                  )
                                                          .search(_model
                                                              .intrumentsTextController
                                                              .text)
                                                          .map((r) => r.object)
                                                          .take(1)
                                                          .toList();
                                                  ;
                                                });
                                                if (_model.instrumentsList
                                                        .where((e) =>
                                                            _model
                                                                .simpleSearchResults1
                                                                .firstOrNull
                                                                ?.name ==
                                                            e.name)
                                                        .toList()
                                                        .firstOrNull ==
                                                    null) {
                                                  _model.addToInstrumentsList(
                                                      intrumentsInstrumentsRecordList
                                                          .where((e) =>
                                                              _model
                                                                  .intrumentsTextController
                                                                  .text ==
                                                              e.name)
                                                          .toList()
                                                          .firstOrNull!);
                                                  safeSetState(() {});
                                                  safeSetState(() {
                                                    _model
                                                        .intrumentsTextController
                                                        ?.clear();
                                                  });
                                                } else {
                                                  safeSetState(() {
                                                    _model
                                                        .intrumentsTextController
                                                        ?.clear();
                                                  });
                                                  return;
                                                }
                                              } else {
                                                return;
                                              }
                                            },
                                          );
                                        }
                                        _model.intrumentsTextController =
                                            textEditingController;
                                        return TextFormField(
                                          key: _model.intrumentsKey,
                                          controller: textEditingController,
                                          focusNode: focusNode,
                                          onEditingComplete: onEditingComplete,
                                          onChanged: (_) =>
                                              EasyDebounce.debounce(
                                            '_model.intrumentsTextController',
                                            Duration(milliseconds: 1000),
                                            () => safeSetState(() {}),
                                          ),
                                          onFieldSubmitted: (_) async {
                                            if ((_model.intrumentsTextController
                                                        .text ==
                                                    _model
                                                        .intrumentsSelectedOption) &&
                                                (_model.intrumentsTextController
                                                            .text !=
                                                        null &&
                                                    _model.intrumentsTextController
                                                            .text !=
                                                        '')) {
                                              if (_model.instrumentsList
                                                      .where((e) =>
                                                          _model
                                                              .intrumentsTextController
                                                              .text ==
                                                          e.name)
                                                      .toList()
                                                      .firstOrNull ==
                                                  null) {
                                                _model.addToInstrumentsList(
                                                    intrumentsInstrumentsRecordList
                                                        .where((e) =>
                                                            _model
                                                                .intrumentsTextController
                                                                .text ==
                                                            e.name)
                                                        .toList()
                                                        .firstOrNull!);
                                                safeSetState(() {});
                                                safeSetState(() {
                                                  _model
                                                      .intrumentsTextController
                                                      ?.clear();
                                                });
                                              } else {
                                                safeSetState(() {
                                                  _model
                                                      .intrumentsTextController
                                                      ?.clear();
                                                });
                                                return;
                                              }
                                            } else {
                                              await showDialog(
                                                context: context,
                                                builder: (alertDialogContext) {
                                                  return AlertDialog(
                                                    title: Text('Erro:'),
                                                    content: Text(
                                                        'Estilo de música não encontrado.'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                alertDialogContext),
                                                        child: Text('Ok'),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                              return;
                                            }
                                          },
                                          autofocus: false,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            labelStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .override(
                                                      fontFamily: 'Poppins',
                                                      letterSpacing: 0.0,
                                                    ),
                                            hintStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .override(
                                                      fontFamily: 'Poppins',
                                                      letterSpacing: 0.0,
                                                    ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFF8DC6BF),
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFCBC65),
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            filled: true,
                                            fillColor:
                                                FlutterFlowTheme.of(context)
                                                    .primaryBackground,
                                            suffixIcon: _model
                                                    .intrumentsTextController!
                                                    .text
                                                    .isNotEmpty
                                                ? InkWell(
                                                    onTap: () async {
                                                      _model
                                                          .intrumentsTextController
                                                          ?.clear();
                                                      safeSetState(() {});
                                                    },
                                                    child: Icon(
                                                      Icons.clear,
                                                      size: 22,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Poppins',
                                                letterSpacing: 0.0,
                                              ),
                                          cursorColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryText,
                                          enableInteractiveSelection: true,
                                          validator: _model
                                              .intrumentsTextControllerValidator
                                              .asValidator(context),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional(-1.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0,
                                    valueOrDefault<double>(
                                      MediaQuery.sizeOf(context).height * 0.015,
                                      0.0,
                                    ),
                                    0.0,
                                    0.0),
                                child: Builder(
                                  builder: (context) {
                                    final intrumentsWrapTags =
                                        _model.instrumentsList.toList();

                                    return Wrap(
                                      spacing: 5.0,
                                      runSpacing: 5.0,
                                      alignment: WrapAlignment.start,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.start,
                                      direction: Axis.horizontal,
                                      runAlignment: WrapAlignment.start,
                                      verticalDirection: VerticalDirection.down,
                                      clipBehavior: Clip.none,
                                      children: List.generate(
                                          intrumentsWrapTags.length,
                                          (intrumentsWrapTagsIndex) {
                                        final intrumentsWrapTagsItem =
                                            intrumentsWrapTags[
                                                intrumentsWrapTagsIndex];
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: Color(0xFFFCBC65),
                                            borderRadius:
                                                BorderRadius.circular(14.0),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        5.0, 0.0, 0.0, 0.0),
                                                child: Text(
                                                  valueOrDefault<String>(
                                                    intrumentsWrapTagsItem.name,
                                                    'Error',
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyLarge
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primary,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              FlutterFlowIconButton(
                                                borderRadius: 8.0,
                                                buttonSize: 30.0,
                                                icon: Icon(
                                                  Icons.close_rounded,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primary,
                                                  size: 14.0,
                                                ),
                                                onPressed: () async {
                                                  _model.removeFromInstrumentsList(
                                                      intrumentsWrapTagsItem);
                                                  safeSetState(() {});
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            0.0,
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).height * 0.05,
                              0.0,
                            )),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Align(
                              alignment: AlignmentDirectional(0.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0,
                                    0.0,
                                    0.0,
                                    valueOrDefault<double>(
                                      MediaQuery.sizeOf(context).height * 0.02,
                                      0.0,
                                    )),
                                child: Text(
                                  'Escolhe o estilo',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Poppins',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional(-1.0, 0.0),
                              child: FutureBuilder<List<MusicStylesRecord>>(
                                future: queryMusicStylesRecordOnce(),
                                builder: (context, snapshot) {
                                  // Customize what your widget looks like when it's loading.
                                  if (!snapshot.hasData) {
                                    return Center(
                                      child: SizedBox(
                                        width: 50.0,
                                        height: 50.0,
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            FlutterFlowTheme.of(context)
                                                .primary,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  List<MusicStylesRecord>
                                      musicStylesMusicStylesRecordList =
                                      snapshot.data!;

                                  return Container(
                                    width:
                                        MediaQuery.sizeOf(context).width * 0.8,
                                    child: Autocomplete<String>(
                                      initialValue: TextEditingValue(),
                                      optionsBuilder: (textEditingValue) {
                                        if (textEditingValue.text == '') {
                                          return const Iterable<String>.empty();
                                        }
                                        return musicStylesMusicStylesRecordList
                                            .map((e) => e.name)
                                            .toList()
                                            .where((option) {
                                          final lowercaseOption =
                                              option.toLowerCase();
                                          return lowercaseOption.contains(
                                              textEditingValue.text
                                                  .toLowerCase());
                                        });
                                      },
                                      optionsViewBuilder:
                                          (context, onSelected, options) {
                                        return AutocompleteOptionsList(
                                          textFieldKey: _model.musicStylesKey,
                                          textController:
                                              _model.musicStylesTextController!,
                                          options: options.toList(),
                                          onSelected: onSelected,
                                          textStyle: TextStyle(),
                                          textHighlightStyle: TextStyle(),
                                          elevation: 4.0,
                                          optionBackgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground,
                                          optionHighlightColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          maxHeight: MediaQuery.sizeOf(context)
                                                  .height *
                                              0.8,
                                        );
                                      },
                                      onSelected: (String selection) {
                                        safeSetState(() =>
                                            _model.musicStylesSelectedOption =
                                                selection);
                                        FocusScope.of(context).unfocus();
                                      },
                                      fieldViewBuilder: (
                                        context,
                                        textEditingController,
                                        focusNode,
                                        onEditingComplete,
                                      ) {
                                        _model.musicStylesFocusNode = focusNode;
                                        if (!musicStylesFocusListenerRegistered) {
                                          musicStylesFocusListenerRegistered =
                                              true;
                                          _model.musicStylesFocusNode!
                                              .addListener(
                                            () async {
                                              if ((_model.musicStylesTextController
                                                          .text ==
                                                      _model
                                                          .musicStylesSelectedOption) &&
                                                  (_model.musicStylesTextController
                                                              .text !=
                                                          null &&
                                                      _model.musicStylesTextController
                                                              .text !=
                                                          '')) {
                                                safeSetState(() {
                                                  _model.simpleSearchResults2 =
                                                      TextSearch(
                                                    musicStylesMusicStylesRecordList
                                                        .map(
                                                          (record) =>
                                                              TextSearchItem
                                                                  .fromTerms(
                                                                      record, [
                                                            record.name!
                                                          ]),
                                                        )
                                                        .toList(),
                                                  )
                                                          .search(_model
                                                              .musicStylesTextController
                                                              .text)
                                                          .map((r) => r.object)
                                                          .take(1)
                                                          .toList();
                                                  ;
                                                });
                                                if (_model.musicStylesList
                                                        .where((e) =>
                                                            _model
                                                                .simpleSearchResults2
                                                                .firstOrNull
                                                                ?.name ==
                                                            e.name)
                                                        .toList()
                                                        .firstOrNull ==
                                                    null) {
                                                  _model.addToMusicStylesList(
                                                      musicStylesMusicStylesRecordList
                                                          .where((e) =>
                                                              _model
                                                                  .musicStylesTextController
                                                                  .text ==
                                                              e.name)
                                                          .toList()
                                                          .firstOrNull!);
                                                  safeSetState(() {});
                                                  safeSetState(() {
                                                    _model
                                                        .musicStylesTextController
                                                        ?.clear();
                                                  });
                                                } else {
                                                  safeSetState(() {
                                                    _model
                                                        .musicStylesTextController
                                                        ?.clear();
                                                  });
                                                  return;
                                                }
                                              } else {
                                                return;
                                              }
                                            },
                                          );
                                        }
                                        _model.musicStylesTextController =
                                            textEditingController;
                                        return TextFormField(
                                          key: _model.musicStylesKey,
                                          controller: textEditingController,
                                          focusNode: focusNode,
                                          onEditingComplete: onEditingComplete,
                                          onChanged: (_) =>
                                              EasyDebounce.debounce(
                                            '_model.musicStylesTextController',
                                            Duration(milliseconds: 1000),
                                            () => safeSetState(() {}),
                                          ),
                                          onFieldSubmitted: (_) async {
                                            if ((_model.musicStylesTextController
                                                        .text ==
                                                    _model
                                                        .musicStylesSelectedOption) &&
                                                (_model.musicStylesTextController
                                                            .text !=
                                                        null &&
                                                    _model.musicStylesTextController
                                                            .text !=
                                                        '')) {
                                              if (_model.musicStylesList
                                                      .where((e) =>
                                                          _model
                                                              .musicStylesTextController
                                                              .text ==
                                                          e.name)
                                                      .toList()
                                                      .firstOrNull ==
                                                  null) {
                                                _model.addToMusicStylesList(
                                                    musicStylesMusicStylesRecordList
                                                        .where((e) =>
                                                            _model
                                                                .musicStylesTextController
                                                                .text ==
                                                            e.name)
                                                        .toList()
                                                        .firstOrNull!);
                                                safeSetState(() {});
                                                safeSetState(() {
                                                  _model
                                                      .musicStylesTextController
                                                      ?.clear();
                                                });
                                              } else {
                                                safeSetState(() {
                                                  _model
                                                      .musicStylesTextController
                                                      ?.clear();
                                                });
                                                return;
                                              }
                                            } else {
                                              await showDialog(
                                                context: context,
                                                builder: (alertDialogContext) {
                                                  return AlertDialog(
                                                    title: Text('Erro:'),
                                                    content: Text(
                                                        'Estilo de música não encontrado.'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                alertDialogContext),
                                                        child: Text('Ok'),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                              return;
                                            }
                                          },
                                          autofocus: false,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            labelStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .override(
                                                      fontFamily: 'Poppins',
                                                      letterSpacing: 0.0,
                                                    ),
                                            hintStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .override(
                                                      fontFamily: 'Poppins',
                                                      letterSpacing: 0.0,
                                                    ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFF8DC6BF),
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFCBC65),
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            filled: true,
                                            fillColor:
                                                FlutterFlowTheme.of(context)
                                                    .primaryBackground,
                                            suffixIcon: _model
                                                    .musicStylesTextController!
                                                    .text
                                                    .isNotEmpty
                                                ? InkWell(
                                                    onTap: () async {
                                                      _model
                                                          .musicStylesTextController
                                                          ?.clear();
                                                      safeSetState(() {});
                                                    },
                                                    child: Icon(
                                                      Icons.clear,
                                                      size: 22,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Poppins',
                                                letterSpacing: 0.0,
                                              ),
                                          cursorColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryText,
                                          enableInteractiveSelection: true,
                                          validator: _model
                                              .musicStylesTextControllerValidator
                                              .asValidator(context),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional(-1.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0,
                                    valueOrDefault<double>(
                                      MediaQuery.sizeOf(context).height * 0.015,
                                      0.0,
                                    ),
                                    0.0,
                                    0.0),
                                child: Builder(
                                  builder: (context) {
                                    final musicStylesWrapTags =
                                        _model.musicStylesList.toList();

                                    return Wrap(
                                      spacing: 5.0,
                                      runSpacing: 5.0,
                                      alignment: WrapAlignment.start,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.start,
                                      direction: Axis.horizontal,
                                      runAlignment: WrapAlignment.start,
                                      verticalDirection: VerticalDirection.down,
                                      clipBehavior: Clip.none,
                                      children: List.generate(
                                          musicStylesWrapTags.length,
                                          (musicStylesWrapTagsIndex) {
                                        final musicStylesWrapTagsItem =
                                            musicStylesWrapTags[
                                                musicStylesWrapTagsIndex];
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: Color(0xFFFCBC65),
                                            borderRadius:
                                                BorderRadius.circular(14.0),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        5.0, 0.0, 0.0, 0.0),
                                                child: Text(
                                                  valueOrDefault<String>(
                                                    musicStylesWrapTagsItem
                                                        .name,
                                                    'Error',
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyLarge
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primary,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              FlutterFlowIconButton(
                                                borderRadius: 8.0,
                                                buttonSize: 30.0,
                                                icon: Icon(
                                                  Icons.close_rounded,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primary,
                                                  size: 14.0,
                                                ),
                                                onPressed: () async {
                                                  _model.removeFromMusicStylesList(
                                                      musicStylesWrapTagsItem);
                                                  safeSetState(() {});
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            0.0,
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).height * 0.05,
                              0.0,
                            )),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Align(
                              alignment: AlignmentDirectional(0.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0,
                                    0.0,
                                    0.0,
                                    valueOrDefault<double>(
                                      MediaQuery.sizeOf(context).height * 0.02,
                                      0.0,
                                    )),
                                child: Text(
                                  'Escolhe a localização',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Poppins',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                            FlutterFlowPlacePicker(
                              iOSGoogleMapsApiKey:
                                  'AIzaSyDtfrG3DVezLbJt2vELUEQmEjJBRAst0TI',
                              androidGoogleMapsApiKey:
                                  'AIzaSyBqnCBTuBKseg7LDd04JPxXABKUUM6zkI0',
                              webGoogleMapsApiKey:
                                  'AIzaSyAMpVykc7HEWGk_MsNtJ3PNmhDkmcCT-tI',
                              onSelect: (place) async {
                                safeSetState(
                                    () => _model.placePickerValue = place);
                              },
                              defaultText: 'Seleciona a tua localização',
                              icon: Icon(
                                Icons.place,
                                color: FlutterFlowTheme.of(context).primary,
                                size: 16.0,
                              ),
                              buttonOptions: FFButtonOptions(
                                width: MediaQuery.sizeOf(context).width * 0.8,
                                height: 45.0,
                                color: FlutterFlowTheme.of(context)
                                    .primaryBackground,
                                textStyle: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      fontFamily: 'Poppins',
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.normal,
                                    ),
                                elevation: 0.0,
                                borderSide: BorderSide(
                                  color: Color(0xFF8DC6BF),
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            0.0,
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).width * 0.1,
                              0.0,
                            ),
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).height * 0.05,
                              0.0,
                            )),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Align(
                              alignment: AlignmentDirectional(0.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0,
                                    0.0,
                                    0.0,
                                    valueOrDefault<double>(
                                      MediaQuery.sizeOf(context).height * 0.02,
                                      0.0,
                                    )),
                                child: Text(
                                  'Escolhe a distância de procura (Km)',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Poppins',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                            SliderTheme(
                              data: SliderThemeData(
                                showValueIndicator: ShowValueIndicator.always,
                              ),
                              child: Slider(
                                activeColor:
                                    FlutterFlowTheme.of(context).primary,
                                inactiveColor:
                                    FlutterFlowTheme.of(context).alternate,
                                min: 0.0,
                                max: 1000.0,
                                value: _model.sliderValue ??= 1000.0,
                                label: _model.sliderValue?.toStringAsFixed(2),
                                onChanged: (newValue) {
                                  newValue =
                                      double.parse(newValue.toStringAsFixed(2));
                                  safeSetState(
                                      () => _model.sliderValue = newValue);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            0.0,
                            0.0,
                            0.0,
                            valueOrDefault<double>(
                              MediaQuery.sizeOf(context).height * 0.075,
                              0.0,
                            )),
                        child: FFButtonWidget(
                          onPressed: () async {
                            if (_model.placePickerValue.latLng != null) {
                              _model.location = _model.placePickerValue.latLng;
                              _model.radiusKm = _model.sliderValue!;
                              safeSetState(() {});
                            } else {
                              _model.radiusKm = _model.sliderValue!;
                              safeSetState(() {});
                            }

                            Navigator.pop(
                                context,
                                FeedFiltersStruct(
                                  instruments: _model.instrumentsList
                                      .map((e) => e.reference)
                                      .toList(),
                                  styles: _model.musicStylesList
                                      .map((e) => e.reference)
                                      .toList(),
                                  location: _model.location,
                                  radiusKm: _model.radiusKm,
                                ));
                          },
                          text: 'Filtrar',
                          options: FFButtonOptions(
                            width: MediaQuery.sizeOf(context).width * 0.3,
                            height: 45.0,
                            padding: EdgeInsetsDirectional.fromSTEB(
                                16.0, 0.0, 16.0, 0.0),
                            iconPadding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 0.0, 0.0, 0.0),
                            color: FlutterFlowTheme.of(context).tertiary,
                            textStyle: FlutterFlowTheme.of(context)
                                .titleSmall
                                .override(
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                  fontSize: 18.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.normal,
                                ),
                            elevation: 0.0,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
