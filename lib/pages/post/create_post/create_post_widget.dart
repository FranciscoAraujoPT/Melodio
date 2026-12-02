import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_autocomplete_options_list.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:text_search/text_search.dart';
import 'create_post_model.dart';
export 'create_post_model.dart';

class CreatePostWidget extends StatefulWidget {
  const CreatePostWidget({
    super.key,
    this.postToBeEdit,
  });

  final DocumentReference? postToBeEdit;

  static String routeName = 'CreatePost';
  static String routePath = '/createPost';

  @override
  State<CreatePostWidget> createState() => _CreatePostWidgetState();
}

class _CreatePostWidgetState extends State<CreatePostWidget>
    with TickerProviderStateMixin {
  late CreatePostModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool musicStylesFocusListenerRegistered = false;
  bool intrumentsFocusListenerRegistered = false;

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreatePostModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (widget!.postToBeEdit != null) {
        await Future.wait([
          Future(() async {
            _model.downloadMedia =
                await actions.getOrderedMediaFilesFromFirebase(
              widget!.postToBeEdit!,
            );
          }),
          Future(() async {
            _model.postDocument =
                await PostRecord.getDocumentOnce(widget!.postToBeEdit!);
            await Future.wait([
              Future(() async {
                for (int loop1Index = 0; loop1Index >= 0; loop1Index++) {
                  final loop$1Items = _model.postDocument?.instruments;
                  if (loop$1Items == null || loop1Index >= loop$1Items.length)
                    break;
                  final currentLoop1Item = loop$1Items[loop1Index];
                  _model.instrumentDocument =
                      await InstrumentsRecord.getDocumentOnce(currentLoop1Item);
                  _model.addToInstrumentsList(_model.instrumentDocument!);
                }
              }),
              Future(() async {
                for (int loop2Index = 0; loop2Index >= 0; loop2Index++) {
                  final loop$2Items = _model.postDocument?.styles;
                  if (loop$2Items == null || loop2Index >= loop$2Items.length)
                    break;
                  final currentLoop2Item = loop$2Items[loop2Index];
                  _model.musicStylesDocument =
                      await MusicStylesRecord.getDocumentOnce(currentLoop2Item);
                  _model.addToMusicStylesList(_model.musicStylesDocument!);
                }
              }),
            ]);
          }),
        ]);
        _model.media = _model.downloadMedia!.toList().cast<FFUploadedFile>();
        safeSetState(() {});
      }
    });

    _model.titleTextController ??= TextEditingController(
        text: (widget!.postToBeEdit != null) &&
                (_model.postDocument?.reference != null)
            ? _model.postDocument?.title
            : '');
    _model.titleFocusNode ??= FocusNode();

    _model.songTextController ??= TextEditingController(
        text: (widget!.postToBeEdit != null) &&
                (_model.postDocument?.reference != null)
            ? _model.postDocument?.songName
            : '');
    _model.songFocusNode ??= FocusNode();

    _model.musicStylesTextController ??= TextEditingController();

    _model.intrumentsTextController ??= TextEditingController();

    animationsMap.addAll({
      'stackOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          VisibilityEffect(duration: 1.ms),
          FadeEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 300.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
        ],
      ),
    });
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.05,
                      0.0,
                    ),
                    0.0,
                    valueOrDefault<double>(
                      MediaQuery.sizeOf(context).height * 0.075,
                      0.0,
                    )),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Align(
                      alignment: AlignmentDirectional(-1.0, 0.0),
                      child: FlutterFlowIconButton(
                        borderColor: Colors.transparent,
                        borderRadius: 30.0,
                        borderWidth: 1.0,
                        buttonSize: 60.0,
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: FlutterFlowTheme.of(context).primary,
                          size: 30.0,
                        ),
                        onPressed: () async {
                          context.pop();
                        },
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            if (valueOrDefault<bool>(
                              _model.media.length >= 1 ? true : false,
                              false,
                            ))
                              Builder(
                                builder: (context) {
                                  final mediaItems =
                                      _model.media.toList().take(5).toList();

                                  return Container(
                                    width: double.infinity,
                                    height:
                                        MediaQuery.sizeOf(context).height * 0.3,
                                    child: CarouselSlider.builder(
                                      itemCount: mediaItems.length,
                                      itemBuilder:
                                          (context, mediaItemsIndex, _) {
                                        final mediaItemsItem =
                                            mediaItems[mediaItemsIndex];
                                        return Container(
                                          width:
                                              MediaQuery.sizeOf(context).width *
                                                  1.0,
                                          height: MediaQuery.sizeOf(context)
                                                  .height *
                                              1.0,
                                          child: custom_widgets.MediaFromBytes(
                                            width: MediaQuery.sizeOf(context)
                                                    .width *
                                                1.0,
                                            height: MediaQuery.sizeOf(context)
                                                    .height *
                                                1.0,
                                            file: mediaItemsItem,
                                            borderRadius: 0.0,
                                          ),
                                        );
                                      },
                                      carouselController:
                                          _model.carouselController ??=
                                              CarouselSliderController(),
                                      options: CarouselOptions(
                                        initialPage: max(
                                            0, min(1, mediaItems.length - 1)),
                                        viewportFraction: 0.5,
                                        disableCenter: true,
                                        enlargeCenterPage: true,
                                        enlargeFactor: 0.25,
                                        enableInfiniteScroll: false,
                                        scrollDirection: Axis.horizontal,
                                        autoPlay: false,
                                        onPageChanged: (index, _) =>
                                            _model.carouselCurrentIndex = index,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            Container(
                              width: MediaQuery.sizeOf(context).width * 1.0,
                              height: MediaQuery.sizeOf(context).height * 0.15,
                              decoration: BoxDecoration(
                                color: Color(0xFFFCBC65),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional(0.0, 0.0),
                                    child: FFButtonWidget(
                                      onPressed: () async {
                                        _model.pickedMedia =
                                            await actions.pickMediaAction(
                                          context,
                                          5,
                                        );
                                        if (_model.pickedMedia!.length >= 1) {
                                          _model.mediaFilesOutput = await actions
                                              .convertMediaFilesToFFUploadedFilesAction(
                                            _model.pickedMedia!.toList(),
                                          );
                                          _model.media = _model
                                              .mediaFilesOutput!
                                              .toList()
                                              .cast<FFUploadedFile>();
                                          safeSetState(() {});
                                        }

                                        safeSetState(() {});
                                      },
                                      text: 'Carregar conteúdo',
                                      options: FFButtonOptions(
                                        height: 40.0,
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16.0, 0.0, 16.0, 0.0),
                                        iconPadding:
                                            EdgeInsetsDirectional.fromSTEB(
                                                0.0, 0.0, 0.0, 0.0),
                                        color: FlutterFlowTheme.of(context)
                                            .tertiary,
                                        textStyle: FlutterFlowTheme.of(context)
                                            .titleSmall
                                            .override(
                                              fontFamily: 'Poppins',
                                              color: Colors.white,
                                              letterSpacing: 0.0,
                                              fontWeight: FontWeight.normal,
                                            ),
                                        elevation: 0.0,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Form(
                              key: _model.formKey,
                              autovalidateMode: AutovalidateMode.disabled,
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).height *
                                              0.05,
                                          0.0,
                                        ),
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).height *
                                              0.05,
                                          0.0,
                                        )),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Text(
                                            'Evento',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Poppins',
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Container(
                                            width: MediaQuery.sizeOf(context)
                                                    .width *
                                                0.8,
                                            child: TextFormField(
                                              controller:
                                                  _model.titleTextController,
                                              focusNode: _model.titleFocusNode,
                                              onChanged: (_) =>
                                                  EasyDebounce.debounce(
                                                '_model.titleTextController',
                                                Duration(milliseconds: 2000),
                                                () => safeSetState(() {}),
                                              ),
                                              autofocus: false,
                                              textInputAction:
                                                  TextInputAction.next,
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
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFF8DC6BF),
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFFFCBC65),
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                errorBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .error,
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                focusedErrorBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .error,
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                filled: true,
                                                fillColor:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                suffixIcon: _model
                                                        .titleTextController!
                                                        .text
                                                        .isNotEmpty
                                                    ? InkWell(
                                                        onTap: () async {
                                                          _model
                                                              .titleTextController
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
                                              style:
                                                  FlutterFlowTheme.of(context)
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
                                                  .titleTextControllerValidator
                                                  .asValidator(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        0.0,
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).height *
                                              0.05,
                                          0.0,
                                        )),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Text(
                                            'Música',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Poppins',
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Container(
                                            width: MediaQuery.sizeOf(context)
                                                    .width *
                                                0.8,
                                            child: TextFormField(
                                              controller:
                                                  _model.songTextController,
                                              focusNode: _model.songFocusNode,
                                              onChanged: (_) =>
                                                  EasyDebounce.debounce(
                                                '_model.songTextController',
                                                Duration(milliseconds: 2000),
                                                () => safeSetState(() {}),
                                              ),
                                              autofocus: false,
                                              textInputAction:
                                                  TextInputAction.next,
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
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFF8DC6BF),
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFFFCBC65),
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                errorBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .error,
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                focusedErrorBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .error,
                                                    width: 1.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                ),
                                                filled: true,
                                                fillColor:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                suffixIcon: _model
                                                        .songTextController!
                                                        .text
                                                        .isNotEmpty
                                                    ? InkWell(
                                                        onTap: () async {
                                                          _model
                                                              .songTextController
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
                                              style:
                                                  FlutterFlowTheme.of(context)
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
                                                  .songTextControllerValidator
                                                  .asValidator(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        0.0,
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).height *
                                              0.05,
                                          0.0,
                                        )),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Text(
                                            'Estilos',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Poppins',
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: FutureBuilder<
                                              List<MusicStylesRecord>>(
                                            future:
                                                queryMusicStylesRecordOnce(),
                                            builder: (context, snapshot) {
                                              // Customize what your widget looks like when it's loading.
                                              if (!snapshot.hasData) {
                                                return Center(
                                                  child: SizedBox(
                                                    width: 50.0,
                                                    height: 50.0,
                                                    child:
                                                        CircularProgressIndicator(
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                              Color>(
                                                        FlutterFlowTheme.of(
                                                                context)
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
                                                    MediaQuery.sizeOf(context)
                                                            .width *
                                                        0.8,
                                                child: Autocomplete<String>(
                                                  initialValue:
                                                      TextEditingValue(),
                                                  optionsBuilder:
                                                      (textEditingValue) {
                                                    if (textEditingValue.text ==
                                                        '') {
                                                      return const Iterable<
                                                          String>.empty();
                                                    }
                                                    return musicStylesMusicStylesRecordList
                                                        .map((e) => e.name)
                                                        .toList()
                                                        .where((option) {
                                                      final lowercaseOption =
                                                          option.toLowerCase();
                                                      return lowercaseOption
                                                          .contains(
                                                              textEditingValue
                                                                  .text
                                                                  .toLowerCase());
                                                    });
                                                  },
                                                  optionsViewBuilder: (context,
                                                      onSelected, options) {
                                                    return AutocompleteOptionsList(
                                                      textFieldKey:
                                                          _model.musicStylesKey,
                                                      textController: _model
                                                          .musicStylesTextController!,
                                                      options: options.toList(),
                                                      onSelected: onSelected,
                                                      textStyle: TextStyle(),
                                                      textHighlightStyle:
                                                          TextStyle(),
                                                      elevation: 4.0,
                                                      optionBackgroundColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryBackground,
                                                      optionHighlightColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryBackground,
                                                      maxHeight:
                                                          MediaQuery.sizeOf(
                                                                      context)
                                                                  .height *
                                                              0.8,
                                                    );
                                                  },
                                                  onSelected:
                                                      (String selection) {
                                                    safeSetState(() => _model
                                                            .musicStylesSelectedOption =
                                                        selection);
                                                    FocusScope.of(context)
                                                        .unfocus();
                                                  },
                                                  fieldViewBuilder: (
                                                    context,
                                                    textEditingController,
                                                    focusNode,
                                                    onEditingComplete,
                                                  ) {
                                                    _model.musicStylesFocusNode =
                                                        focusNode;
                                                    if (!musicStylesFocusListenerRegistered) {
                                                      musicStylesFocusListenerRegistered =
                                                          true;
                                                      _model
                                                          .musicStylesFocusNode!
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
                                                              _model.simpleSearchResults1 =
                                                                  TextSearch(
                                                                musicStylesMusicStylesRecordList
                                                                    .map(
                                                                      (record) =>
                                                                          TextSearchItem.fromTerms(
                                                                              record,
                                                                              [
                                                                            record.name!
                                                                          ]),
                                                                    )
                                                                    .toList(),
                                                              )
                                                                      .search(_model
                                                                          .musicStylesTextController
                                                                          .text)
                                                                      .map((r) =>
                                                                          r.object)
                                                                      .take(1)
                                                                      .toList();
                                                              ;
                                                            });
                                                            if (_model
                                                                    .musicStylesList
                                                                    .where((e) =>
                                                                        e.name ==
                                                                        _model
                                                                            .simpleSearchResults1
                                                                            .firstOrNull
                                                                            ?.name)
                                                                    .toList()
                                                                    .firstOrNull ==
                                                                null) {
                                                              _model.addToMusicStylesList(_model
                                                                  .musicStylesList
                                                                  .where((e) =>
                                                                      e.name ==
                                                                      _model
                                                                          .simpleSearchResults1
                                                                          .firstOrNull
                                                                          ?.name)
                                                                  .toList()
                                                                  .firstOrNull!);
                                                              safeSetState(
                                                                  () {});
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
                                                      key:
                                                          _model.musicStylesKey,
                                                      controller:
                                                          textEditingController,
                                                      focusNode: focusNode,
                                                      onEditingComplete:
                                                          onEditingComplete,
                                                      onChanged: (_) =>
                                                          EasyDebounce.debounce(
                                                        '_model.musicStylesTextController',
                                                        Duration(
                                                            milliseconds: 1000),
                                                        () =>
                                                            safeSetState(() {}),
                                                      ),
                                                      onFieldSubmitted:
                                                          (_) async {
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
                                                          if (_model
                                                                  .musicStylesList
                                                                  .where((e) =>
                                                                      e.name ==
                                                                      _model
                                                                          .musicStylesSelectedOption)
                                                                  .toList()
                                                                  .firstOrNull ==
                                                              null) {
                                                            _model.addToMusicStylesList(
                                                                musicStylesMusicStylesRecordList
                                                                    .where((e) =>
                                                                        e.name ==
                                                                        _model
                                                                            .musicStylesSelectedOption)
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
                                                            builder:
                                                                (alertDialogContext) {
                                                              return AlertDialog(
                                                                title: Text(
                                                                    'Erro:'),
                                                                content: Text(
                                                                    'Estilo de música não encontrado.'),
                                                                actions: [
                                                                  TextButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                            alertDialogContext),
                                                                    child: Text(
                                                                        'Ok'),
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
                                                      decoration:
                                                          InputDecoration(
                                                        isDense: true,
                                                        labelStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Poppins',
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                        hintStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Poppins',
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: Color(
                                                                0xFF8DC6BF),
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: Color(
                                                                0xFFFCBC65),
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        errorBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .error,
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        focusedErrorBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .error,
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        filled: true,
                                                        fillColor:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primaryBackground,
                                                        suffixIcon: _model
                                                                .musicStylesTextController!
                                                                .text
                                                                .isNotEmpty
                                                            ? InkWell(
                                                                onTap:
                                                                    () async {
                                                                  _model
                                                                      .musicStylesTextController
                                                                      ?.clear();
                                                                  safeSetState(
                                                                      () {});
                                                                },
                                                                child: Icon(
                                                                  Icons.clear,
                                                                  size: 22,
                                                                ),
                                                              )
                                                            : null,
                                                      ),
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .bodyMedium
                                                          .override(
                                                            fontFamily:
                                                                'Poppins',
                                                            letterSpacing: 0.0,
                                                          ),
                                                      cursorColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      enableInteractiveSelection:
                                                          true,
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
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    0.0,
                                                    valueOrDefault<double>(
                                                      MediaQuery.sizeOf(context)
                                                              .height *
                                                          0.015,
                                                      0.0,
                                                    ),
                                                    0.0,
                                                    0.0),
                                            child: Builder(
                                              builder: (context) {
                                                final musicStylesWrapTags =
                                                    _model.musicStylesList
                                                        .toList();

                                                return Wrap(
                                                  spacing: 5.0,
                                                  runSpacing: 5.0,
                                                  alignment:
                                                      WrapAlignment.start,
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.start,
                                                  direction: Axis.horizontal,
                                                  runAlignment:
                                                      WrapAlignment.start,
                                                  verticalDirection:
                                                      VerticalDirection.down,
                                                  clipBehavior: Clip.none,
                                                  children: List.generate(
                                                      musicStylesWrapTags
                                                          .length,
                                                      (musicStylesWrapTagsIndex) {
                                                    final musicStylesWrapTagsItem =
                                                        musicStylesWrapTags[
                                                            musicStylesWrapTagsIndex];
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        color:
                                                            Color(0xFFFCBC65),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(14.0),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        5.0,
                                                                        0.0,
                                                                        0.0,
                                                                        0.0),
                                                            child: Text(
                                                              valueOrDefault<
                                                                  String>(
                                                                musicStylesWrapTagsItem
                                                                    .name,
                                                                'Error',
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLarge
                                                                  .override(
                                                                    fontFamily:
                                                                        'Poppins',
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ),
                                                          FlutterFlowIconButton(
                                                            borderRadius: 8.0,
                                                            buttonSize: 30.0,
                                                            icon: Icon(
                                                              Icons
                                                                  .close_rounded,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primary,
                                                              size: 14.0,
                                                            ),
                                                            onPressed:
                                                                () async {
                                                              _model.removeFromMusicStylesList(
                                                                  musicStylesWrapTagsItem);
                                                              safeSetState(
                                                                  () {});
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
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        0.0,
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).width *
                                              0.1,
                                          0.0,
                                        ),
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).height *
                                              0.05,
                                          0.0,
                                        )),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Text(
                                            'Instrumentos',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Poppins',
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: FutureBuilder<
                                              List<InstrumentsRecord>>(
                                            future:
                                                queryInstrumentsRecordOnce(),
                                            builder: (context, snapshot) {
                                              // Customize what your widget looks like when it's loading.
                                              if (!snapshot.hasData) {
                                                return Center(
                                                  child: SizedBox(
                                                    width: 50.0,
                                                    height: 50.0,
                                                    child:
                                                        CircularProgressIndicator(
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                              Color>(
                                                        FlutterFlowTheme.of(
                                                                context)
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
                                                    MediaQuery.sizeOf(context)
                                                            .width *
                                                        0.8,
                                                child: Autocomplete<String>(
                                                  initialValue:
                                                      TextEditingValue(),
                                                  optionsBuilder:
                                                      (textEditingValue) {
                                                    if (textEditingValue.text ==
                                                        '') {
                                                      return const Iterable<
                                                          String>.empty();
                                                    }
                                                    return intrumentsInstrumentsRecordList
                                                        .map((e) => e.name)
                                                        .toList()
                                                        .where((option) {
                                                      final lowercaseOption =
                                                          option.toLowerCase();
                                                      return lowercaseOption
                                                          .contains(
                                                              textEditingValue
                                                                  .text
                                                                  .toLowerCase());
                                                    });
                                                  },
                                                  optionsViewBuilder: (context,
                                                      onSelected, options) {
                                                    return AutocompleteOptionsList(
                                                      textFieldKey:
                                                          _model.intrumentsKey,
                                                      textController: _model
                                                          .intrumentsTextController!,
                                                      options: options.toList(),
                                                      onSelected: onSelected,
                                                      textStyle: TextStyle(),
                                                      textHighlightStyle:
                                                          TextStyle(),
                                                      elevation: 4.0,
                                                      optionBackgroundColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryBackground,
                                                      optionHighlightColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryBackground,
                                                      maxHeight:
                                                          MediaQuery.sizeOf(
                                                                      context)
                                                                  .height *
                                                              0.8,
                                                    );
                                                  },
                                                  onSelected:
                                                      (String selection) {
                                                    safeSetState(() => _model
                                                            .intrumentsSelectedOption =
                                                        selection);
                                                    FocusScope.of(context)
                                                        .unfocus();
                                                  },
                                                  fieldViewBuilder: (
                                                    context,
                                                    textEditingController,
                                                    focusNode,
                                                    onEditingComplete,
                                                  ) {
                                                    _model.intrumentsFocusNode =
                                                        focusNode;
                                                    if (!intrumentsFocusListenerRegistered) {
                                                      intrumentsFocusListenerRegistered =
                                                          true;
                                                      _model
                                                          .intrumentsFocusNode!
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
                                                              _model.simpleSearchResults2 =
                                                                  TextSearch(
                                                                intrumentsInstrumentsRecordList
                                                                    .map(
                                                                      (record) =>
                                                                          TextSearchItem.fromTerms(
                                                                              record,
                                                                              [
                                                                            record.name!
                                                                          ]),
                                                                    )
                                                                    .toList(),
                                                              )
                                                                      .search(_model
                                                                          .intrumentsTextController
                                                                          .text)
                                                                      .map((r) =>
                                                                          r.object)
                                                                      .take(1)
                                                                      .toList();
                                                              ;
                                                            });
                                                            if (_model
                                                                    .musicStylesList
                                                                    .where((e) =>
                                                                        e.name ==
                                                                        _model
                                                                            .simpleSearchResults2
                                                                            .firstOrNull
                                                                            ?.name)
                                                                    .toList()
                                                                    .firstOrNull ==
                                                                null) {
                                                              _model.addToMusicStylesList(_model
                                                                  .musicStylesList
                                                                  .where((e) =>
                                                                      e.name ==
                                                                      _model
                                                                          .simpleSearchResults2
                                                                          .firstOrNull
                                                                          ?.name)
                                                                  .toList()
                                                                  .firstOrNull!);
                                                              safeSetState(
                                                                  () {});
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
                                                      controller:
                                                          textEditingController,
                                                      focusNode: focusNode,
                                                      onEditingComplete:
                                                          onEditingComplete,
                                                      onChanged: (_) =>
                                                          EasyDebounce.debounce(
                                                        '_model.intrumentsTextController',
                                                        Duration(
                                                            milliseconds: 1000),
                                                        () =>
                                                            safeSetState(() {}),
                                                      ),
                                                      onFieldSubmitted:
                                                          (_) async {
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
                                                          if (_model
                                                                  .musicStylesList
                                                                  .where((e) =>
                                                                      e.name ==
                                                                      _model
                                                                          .intrumentsSelectedOption)
                                                                  .toList()
                                                                  .firstOrNull ==
                                                              null) {
                                                            _model.addToInstrumentsList(
                                                                intrumentsInstrumentsRecordList
                                                                    .where((e) =>
                                                                        e.name ==
                                                                        _model
                                                                            .intrumentsSelectedOption)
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
                                                            builder:
                                                                (alertDialogContext) {
                                                              return AlertDialog(
                                                                title: Text(
                                                                    'Erro:'),
                                                                content: Text(
                                                                    'Estilo de música não encontrado.'),
                                                                actions: [
                                                                  TextButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                            alertDialogContext),
                                                                    child: Text(
                                                                        'Ok'),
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
                                                      decoration:
                                                          InputDecoration(
                                                        isDense: true,
                                                        labelStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Poppins',
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                        hintStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Poppins',
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: Color(
                                                                0xFF8DC6BF),
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: Color(
                                                                0xFFFCBC65),
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        errorBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .error,
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        focusedErrorBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .error,
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                        filled: true,
                                                        fillColor:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primaryBackground,
                                                        suffixIcon: _model
                                                                .intrumentsTextController!
                                                                .text
                                                                .isNotEmpty
                                                            ? InkWell(
                                                                onTap:
                                                                    () async {
                                                                  _model
                                                                      .intrumentsTextController
                                                                      ?.clear();
                                                                  safeSetState(
                                                                      () {});
                                                                },
                                                                child: Icon(
                                                                  Icons.clear,
                                                                  size: 22,
                                                                ),
                                                              )
                                                            : null,
                                                      ),
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .bodyMedium
                                                          .override(
                                                            fontFamily:
                                                                'Poppins',
                                                            letterSpacing: 0.0,
                                                          ),
                                                      cursorColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      enableInteractiveSelection:
                                                          true,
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
                                          alignment:
                                              AlignmentDirectional(-1.0, 0.0),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    0.0,
                                                    valueOrDefault<double>(
                                                      MediaQuery.sizeOf(context)
                                                              .height *
                                                          0.015,
                                                      0.0,
                                                    ),
                                                    0.0,
                                                    0.0),
                                            child: Builder(
                                              builder: (context) {
                                                final intrumentsWrapTags =
                                                    _model.instrumentsList
                                                        .toList();

                                                return Wrap(
                                                  spacing: 5.0,
                                                  runSpacing: 5.0,
                                                  alignment:
                                                      WrapAlignment.start,
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.start,
                                                  direction: Axis.horizontal,
                                                  runAlignment:
                                                      WrapAlignment.start,
                                                  verticalDirection:
                                                      VerticalDirection.down,
                                                  clipBehavior: Clip.none,
                                                  children: List.generate(
                                                      intrumentsWrapTags.length,
                                                      (intrumentsWrapTagsIndex) {
                                                    final intrumentsWrapTagsItem =
                                                        intrumentsWrapTags[
                                                            intrumentsWrapTagsIndex];
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        color:
                                                            Color(0xFFFCBC65),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(14.0),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        5.0,
                                                                        0.0,
                                                                        0.0,
                                                                        0.0),
                                                            child: Text(
                                                              valueOrDefault<
                                                                  String>(
                                                                intrumentsWrapTagsItem
                                                                    .name,
                                                                'Error',
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLarge
                                                                  .override(
                                                                    fontFamily:
                                                                        'Poppins',
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ),
                                                          FlutterFlowIconButton(
                                                            borderRadius: 8.0,
                                                            buttonSize: 30.0,
                                                            icon: Icon(
                                                              Icons
                                                                  .close_rounded,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primary,
                                                              size: 14.0,
                                                            ),
                                                            onPressed:
                                                                () async {
                                                              _model.removeFromInstrumentsList(
                                                                  intrumentsWrapTagsItem);
                                                              safeSetState(
                                                                  () {});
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
                              child: FFButtonWidget(
                                onPressed: () async {
                                  var _shouldSetState = false;
                                  if (_model.media.length >= 1) {
                                    if (_model.formKey.currentState == null ||
                                        !_model.formKey.currentState!
                                            .validate()) {
                                      return;
                                    }
                                    _model.mediaContent = null;
                                    safeSetState(() {});
                                    for (int loop1Index = 0;
                                        loop1Index >= 0;
                                        loop1Index++) {
                                      final loop$1Items = _model.media;
                                      if (loop1Index >= loop$1Items.length)
                                        break;
                                      final currentLoop1Item =
                                          loop$1Items[loop1Index];
                                      {
                                        safeSetState(() => _model
                                            .isDataUploading_cloudMedia = true);
                                        var selectedUploadedFiles =
                                            <FFUploadedFile>[];
                                        var selectedMedia = <SelectedFile>[];
                                        var downloadUrls = <String>[];
                                        try {
                                          showUploadMessage(
                                            context,
                                            'Uploading file...',
                                            showLoading: true,
                                          );
                                          selectedUploadedFiles =
                                              currentLoop1Item.bytes!.isNotEmpty
                                                  ? [currentLoop1Item]
                                                  : <FFUploadedFile>[];
                                          selectedMedia =
                                              selectedFilesFromUploadedFiles(
                                            selectedUploadedFiles,
                                          );
                                          downloadUrls = (await Future.wait(
                                            selectedMedia.map(
                                              (m) async => await uploadData(
                                                  m.storagePath, m.bytes),
                                            ),
                                          ))
                                              .where((u) => u != null)
                                              .map((u) => u!)
                                              .toList();
                                        } finally {
                                          ScaffoldMessenger.of(context)
                                              .hideCurrentSnackBar();
                                          _model.isDataUploading_cloudMedia =
                                              false;
                                        }
                                        if (selectedUploadedFiles.length ==
                                                selectedMedia.length &&
                                            downloadUrls.length ==
                                                selectedMedia.length) {
                                          safeSetState(() {
                                            _model.uploadedLocalFile_cloudMedia =
                                                selectedUploadedFiles.first;
                                            _model.uploadedFileUrl_cloudMedia =
                                                downloadUrls.first;
                                          });
                                          showUploadMessage(
                                              context, 'Success!');
                                        } else {
                                          safeSetState(() {});
                                          showUploadMessage(
                                              context, 'Failed to upload data');
                                          return;
                                        }
                                      }

                                      if (functions
                                              .getMediaPath(currentLoop1Item)
                                              .toString() ==
                                          '0') {
                                        _model.updateMediaContentStruct(
                                          (e) => e
                                            ..updateImages(
                                              (e) => e.add(ImagesStruct(
                                                imageUrl: _model
                                                    .uploadedFileUrl_cloudMedia,
                                                order: _model.mediaIndex,
                                                position: (_model.pickedMedia
                                                        ?.elementAtOrNull(
                                                            _model.mediaIndex))
                                                    ?.position,
                                              )),
                                            ),
                                        );
                                      } else if (functions
                                              .getMediaPath(currentLoop1Item)
                                              .toString() ==
                                          '1') {
                                        _model.thumbnail = await actions
                                            .generateVideoThumbnail(
                                          _model.uploadedFileUrl_cloudMedia,
                                        );
                                        _shouldSetState = true;
                                        _model.updateMediaContentStruct(
                                          (e) => e
                                            ..updateVideos(
                                              (e) => e.add(VideosStruct(
                                                videoUrl: _model
                                                    .uploadedFileUrl_cloudMedia,
                                                order: _model.mediaIndex,
                                                thumbnail: _model.thumbnail,
                                                position: (_model.pickedMedia
                                                        ?.elementAtOrNull(
                                                            _model.mediaIndex))
                                                    ?.position,
                                              )),
                                            ),
                                        );
                                      } else if (functions
                                              .getMediaPath(currentLoop1Item)
                                              .toString() ==
                                          '2') {
                                        _model.updateMediaContentStruct(
                                          (e) => e
                                            ..updateSounds(
                                              (e) => e.add(AudiosStruct(
                                                soundUrl: _model
                                                    .uploadedFileUrl_cloudMedia,
                                                order: _model.mediaIndex,
                                              )),
                                            ),
                                        );
                                      } else {
                                        if (_shouldSetState)
                                          safeSetState(() {});
                                        return;
                                      }

                                      _model.mediaIndex = _model.mediaIndex + 1;
                                      safeSetState(() {});
                                    }
                                    _model.artist = await queryArtistRecordOnce(
                                      parent: currentUserReference,
                                      singleRecord: true,
                                    ).then((s) => s.firstOrNull);
                                    _shouldSetState = true;
                                    if (widget!.postToBeEdit != null) {
                                      await widget!.postToBeEdit!.update({
                                        ...createPostRecordData(
                                          mediaContent: updateMediaStruct(
                                            _model.mediaContent,
                                            clearUnsetFields: false,
                                          ),
                                          title:
                                              _model.titleTextController.text,
                                          songName:
                                              _model.songTextController.text,
                                          user: currentUserReference,
                                          uid: widget!.postToBeEdit?.id,
                                        ),
                                        ...mapToFirestore(
                                          {
                                            'instruments': _model
                                                .instrumentsList
                                                .map((e) => e.reference)
                                                .toList(),
                                            'styles': _model.musicStylesList
                                                .map((e) => e.reference)
                                                .toList(),
                                          },
                                        ),
                                      });

                                      context.goNamed(
                                        ProfileWidget.routeName,
                                        queryParameters: {
                                          'userRef': serializeParam(
                                            currentUserReference,
                                            ParamType.DocumentReference,
                                          ),
                                        }.withoutNulls,
                                        extra: <String, dynamic>{
                                          '__transition_info__': TransitionInfo(
                                            hasTransition: true,
                                            transitionType:
                                                PageTransitionType.fade,
                                            duration: Duration(milliseconds: 0),
                                          ),
                                        },
                                      );
                                    } else {
                                      var postRecordReference =
                                          PostRecord.collection.doc();
                                      await postRecordReference.set({
                                        ...createPostRecordData(
                                          mediaContent: updateMediaStruct(
                                            _model.mediaContent,
                                            clearUnsetFields: false,
                                            create: true,
                                          ),
                                          title:
                                              _model.titleTextController.text,
                                          songName:
                                              _model.songTextController.text,
                                          user: currentUserReference,
                                          createdAt: getCurrentTimestamp,
                                        ),
                                        ...mapToFirestore(
                                          {
                                            'instruments': _model
                                                .instrumentsList
                                                .map((e) => e.reference)
                                                .toList(),
                                            'styles': _model.musicStylesList
                                                .map((e) => e.reference)
                                                .toList(),
                                          },
                                        ),
                                      });
                                      _model.newPost =
                                          PostRecord.getDocumentFromData({
                                        ...createPostRecordData(
                                          mediaContent: updateMediaStruct(
                                            _model.mediaContent,
                                            clearUnsetFields: false,
                                            create: true,
                                          ),
                                          title:
                                              _model.titleTextController.text,
                                          songName:
                                              _model.songTextController.text,
                                          user: currentUserReference,
                                          createdAt: getCurrentTimestamp,
                                        ),
                                        ...mapToFirestore(
                                          {
                                            'instruments': _model
                                                .instrumentsList
                                                .map((e) => e.reference)
                                                .toList(),
                                            'styles': _model.musicStylesList
                                                .map((e) => e.reference)
                                                .toList(),
                                          },
                                        ),
                                      }, postRecordReference);
                                      _shouldSetState = true;
                                      if (_model.artist?.reference != null) {
                                        await _model.artist!.reference.update({
                                          ...mapToFirestore(
                                            {
                                              'posts': FieldValue.arrayUnion(
                                                  [_model.newPost?.reference]),
                                            },
                                          ),
                                        });
                                      } else {
                                        await ArtistRecord.createDoc(
                                                currentUserReference!)
                                            .set({
                                          ...mapToFirestore(
                                            {
                                              'posts': [
                                                _model.newPost?.reference
                                              ],
                                            },
                                          ),
                                        });
                                      }

                                      await _model.newPost!.reference
                                          .update(createPostRecordData(
                                        uid: _model.newPost?.reference.id,
                                      ));

                                      context.goNamed(
                                        PremiumPostWidget.routeName,
                                        queryParameters: {
                                          'postRef': serializeParam(
                                            _model.newPost?.reference,
                                            ParamType.DocumentReference,
                                          ),
                                          'isAds': serializeParam(
                                            false,
                                            ParamType.bool,
                                          ),
                                        }.withoutNulls,
                                        extra: <String, dynamic>{
                                          '__transition_info__': TransitionInfo(
                                            hasTransition: true,
                                            transitionType:
                                                PageTransitionType.fade,
                                            duration: Duration(milliseconds: 0),
                                          ),
                                        },
                                      );
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context)
                                        .clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Introduz pelo menos uma foto/video/audio.',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        duration: Duration(milliseconds: 4000),
                                        backgroundColor:
                                            FlutterFlowTheme.of(context)
                                                .primaryBackground,
                                      ),
                                    );
                                    if (_shouldSetState) safeSetState(() {});
                                    return;
                                  }

                                  if (_shouldSetState) safeSetState(() {});
                                },
                                text: 'Publicar',
                                options: FFButtonOptions(
                                  height: 40.0,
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
            ],
          ).animateOnPageLoad(animationsMap['stackOnPageLoadAnimation']!),
        ),
      ),
    );
  }
}
