import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/components/profile/new_post_overlay/new_post_overlay_widget.dart';
import '/components/profile/user_profile_ads/user_profile_ads_widget.dart';
import '/components/profile/user_profile_description/user_profile_description_widget.dart';
import '/components/profile/user_profile_posts/user_profile_posts_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_autocomplete_options_list.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/place.dart';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import '/flutter_flow/random_data_util.dart' as random_data;
import '/index.dart';
import 'dart:async';
import 'package:badges/badges.dart' as badges;
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:text_search/text_search.dart';
import 'profile_model.dart';
export 'profile_model.dart';

class ProfileWidget extends StatefulWidget {
  const ProfileWidget({
    super.key,
    this.userRef,
  });

  final DocumentReference? userRef;

  static String routeName = 'Profile';
  static String routePath = '/profile';

  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget>
    with TickerProviderStateMixin {
  late ProfileModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool musicStylesFocusListenerRegistered = false;
  bool instrumentsFocusListenerRegistered = false;

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ProfileModel());

    _model.descriptionFocusNode ??= FocusNode();

    _model.musicStylesTextController ??= TextEditingController();

    _model.instrumentsTextController ??= TextEditingController();

    _model.repertoireTextController ??= TextEditingController();
    _model.repertoireFocusNode ??= FocusNode();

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
    return FutureBuilder<UserRecord>(
      future: (_model.documentRequestCompleter ??= Completer<UserRecord>()
            ..complete(UserRecord.getDocumentOnce(widget!.userRef != null
                ? widget!.userRef!
                : currentUserReference!)))
          .future,
      builder: (context, snapshot) {
        // Customize what your widget looks like when it's loading.
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: Center(
              child: SizedBox(
                width: 50.0,
                height: 50.0,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    FlutterFlowTheme.of(context).primary,
                  ),
                ),
              ),
            ),
          );
        }

        final profileUserRecord = snapshot.data!;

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
              child: Padding(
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
                child: Stack(
                  children: [
                    Container(
                      width: MediaQuery.sizeOf(context).width * 1.0,
                      height: MediaQuery.sizeOf(context).height * 1.0,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).primaryBackground,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                    context.safePop();
                                  },
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional(0.0, 0.0),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0,
                                        valueOrDefault<double>(
                                          MediaQuery.sizeOf(context).height *
                                              0.03,
                                          0.0,
                                        ),
                                        0.0,
                                        0.0),
                                    child: Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          0.2,
                                      height: MediaQuery.sizeOf(context).width *
                                          0.2,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                      ),
                                      child: CachedNetworkImage(
                                        fadeInDuration:
                                            Duration(milliseconds: 500),
                                        fadeOutDuration:
                                            Duration(milliseconds: 500),
                                        imageUrl: profileUserRecord.photoUrl,
                                        fit: BoxFit.cover,
                                        errorWidget:
                                            (context, error, stackTrace) =>
                                                Image.asset(
                                          'assets/images/error_image.png',
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0, 0.0, 16.0, 0.0),
                                child: Container(
                                  height: 60.0,
                                  decoration: BoxDecoration(),
                                  child: badges.Badge(
                                    badgeContent: Text(
                                      '1',
                                      style: FlutterFlowTheme.of(context)
                                          .titleSmall
                                          .override(
                                            fontFamily: 'Poppins',
                                            color: Colors.white,
                                            letterSpacing: 0.0,
                                          ),
                                    ),
                                    showBadge: true,
                                    shape: badges.BadgeShape.circle,
                                    badgeColor:
                                        FlutterFlowTheme.of(context).primary,
                                    elevation: 4.0,
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        8.0, 8.0, 8.0, 8.0),
                                    position: badges.BadgePosition.topEnd(),
                                    animationType:
                                        badges.BadgeAnimationType.scale,
                                    toAnimate: true,
                                    child: Icon(
                                      Icons.notifications_none,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      size: 30.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            valueOrDefault<String>(
                              profileUserRecord.displayName,
                              'Error',
                            ),
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: 'Poppins',
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontSize: 16.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            'Voz | Jazz',
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: 'Poppins',
                                  letterSpacing: 0.0,
                                ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                valueOrDefault<double>(
                                  MediaQuery.sizeOf(context).width * 0.05,
                                  0.0,
                                ),
                                valueOrDefault<double>(
                                  MediaQuery.sizeOf(context).height * 0.05,
                                  0.0,
                                ),
                                valueOrDefault<double>(
                                  MediaQuery.sizeOf(context).width * 0.05,
                                  0.0,
                                ),
                                0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                AuthUserStreamWidget(
                                  builder: (context) => FFButtonWidget(
                                    onPressed: () async {
                                      if ((widget!.userRef != null) &&
                                          (widget!.userRef !=
                                              currentUserReference)) {
                                        if ((currentUserDocument?.favourites
                                                        ?.toList() ??
                                                    [])
                                                .contains(widget!.userRef) ==
                                            true) {
                                          await currentUserReference!.update({
                                            ...mapToFirestore(
                                              {
                                                'favourites':
                                                    FieldValue.arrayRemove(
                                                        [widget!.userRef]),
                                              },
                                            ),
                                          });
                                          safeSetState(() => _model
                                              .documentRequestCompleter = null);
                                          await _model
                                              .waitForDocumentRequestCompleted();
                                        } else {
                                          await currentUserReference!.update({
                                            ...mapToFirestore(
                                              {
                                                'favourites':
                                                    FieldValue.arrayUnion(
                                                        [widget!.userRef]),
                                              },
                                            ),
                                          });
                                          safeSetState(() => _model
                                              .documentRequestCompleter = null);
                                          await _model
                                              .waitForDocumentRequestCompleted();
                                        }
                                      } else {
                                        if (_model.editProfileFlag == false) {
                                          if ((_model.musicStylesList.length ==
                                                  0) &&
                                              (_model.instrumentsList.length ==
                                                  0)) {
                                            _model.artistIntrumentsStyles =
                                                await queryArtistRecordOnce(
                                              parent:
                                                  profileUserRecord.reference,
                                              singleRecord: true,
                                            ).then((s) => s.firstOrNull);
                                            await Future.wait([
                                              Future(() async {
                                                for (int loop1Index = 0;
                                                    loop1Index >= 0;
                                                    loop1Index++) {
                                                  final loop$1Items = _model
                                                      .artistIntrumentsStyles
                                                      ?.musicStyles;
                                                  if (loop$1Items == null ||
                                                      loop1Index >=
                                                          loop$1Items.length)
                                                    break;
                                                  final currentLoop1Item =
                                                      loop$1Items[loop1Index];
                                                  _model.musicStyles =
                                                      await MusicStylesRecord
                                                          .getDocumentOnce(
                                                              currentLoop1Item);
                                                  _model.addToMusicStylesList(
                                                      _model.musicStyles!);
                                                }
                                              }),
                                              Future(() async {
                                                for (int loop2Index = 0;
                                                    loop2Index >= 0;
                                                    loop2Index++) {
                                                  final loop$2Items = _model
                                                      .artistIntrumentsStyles
                                                      ?.instruments;
                                                  if (loop$2Items == null ||
                                                      loop2Index >=
                                                          loop$2Items.length)
                                                    break;
                                                  final currentLoop2Item =
                                                      loop$2Items[loop2Index];
                                                  _model.instrument =
                                                      await InstrumentsRecord
                                                          .getDocumentOnce(
                                                              currentLoop2Item);
                                                  _model.addToInstrumentsList(
                                                      _model.instrument!);
                                                }
                                              }),
                                            ]);
                                            _model.repertoireList = _model
                                                .artistIntrumentsStyles!
                                                .repertoire
                                                .toList()
                                                .cast<String>();
                                            safeSetState(() {});
                                          }
                                          _model.editProfileFlag = true;
                                          _model.userLocation =
                                              profileUserRecord.location;
                                          safeSetState(() {});
                                        } else {
                                          _model.editProfileFlag = false;
                                          safeSetState(() {});
                                        }
                                      }

                                      safeSetState(() {});
                                    },
                                    text: valueOrDefault<String>(
                                      currentUserReference ==
                                              profileUserRecord.reference
                                          ? 'Editar informações'
                                          : 'Adicionar favoritos',
                                      'Adicionar favoritos',
                                    ),
                                    options: FFButtonOptions(
                                      width: MediaQuery.sizeOf(context).width *
                                          0.4,
                                      height: 40.0,
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          16.0, 0.0, 16.0, 0.0),
                                      iconPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                              0.0, 0.0, 0.0, 0.0),
                                      color: valueOrDefault<Color>(
                                        (_model.editProfileFlag == true) ||
                                                ((widget!.userRef != null) &&
                                                    (widget!.userRef !=
                                                        currentUserReference) &&
                                                    ((currentUserDocument
                                                                    ?.favourites
                                                                    ?.toList() ??
                                                                [])
                                                            .contains(widget!
                                                                .userRef) ==
                                                        true))
                                            ? Color(0xFF8DC6BF)
                                            : FlutterFlowTheme.of(context)
                                                .primaryBackground,
                                        FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                      ),
                                      textStyle: FlutterFlowTheme.of(context)
                                          .titleSmall
                                          .override(
                                            fontFamily: 'Poppins',
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            fontSize: 14.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.normal,
                                          ),
                                      elevation: 0.0,
                                      borderSide: BorderSide(
                                        color: Color(0xFF8DC6BF),
                                      ),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                ),
                                FFButtonWidget(
                                  onPressed: () async {
                                    if ((widget!.userRef != null) &&
                                        (widget!.userRef !=
                                            currentUserReference)) {
                                      _model.chatOption1 =
                                          await queryChatsRecordOnce(
                                        queryBuilder: (chatsRecord) =>
                                            chatsRecord
                                                .where(
                                                  'user_a',
                                                  isEqualTo:
                                                      currentUserReference,
                                                )
                                                .where(
                                                  'user_b',
                                                  isEqualTo: widget!.userRef,
                                                ),
                                        singleRecord: true,
                                      ).then((s) => s.firstOrNull);
                                      if (_model.chatOption1?.reference !=
                                          null) {
                                        context.pushNamed(
                                          ChatDetailsWidget.routeName,
                                          queryParameters: {
                                            'chatRef': serializeParam(
                                              _model.chatOption1,
                                              ParamType.Document,
                                            ),
                                          }.withoutNulls,
                                          extra: <String, dynamic>{
                                            'chatRef': _model.chatOption1,
                                          },
                                        );
                                      } else {
                                        _model.chatOption2 =
                                            await queryChatsRecordOnce(
                                          queryBuilder: (chatsRecord) =>
                                              chatsRecord
                                                  .where(
                                                    'user_a',
                                                    isEqualTo: widget!.userRef,
                                                  )
                                                  .where(
                                                    'user_b',
                                                    isEqualTo:
                                                        currentUserReference,
                                                  ),
                                          singleRecord: true,
                                        ).then((s) => s.firstOrNull);
                                        if (_model.chatOption2?.reference !=
                                            null) {
                                          context.pushNamed(
                                            ChatDetailsWidget.routeName,
                                            queryParameters: {
                                              'chatRef': serializeParam(
                                                _model.chatOption2,
                                                ParamType.Document,
                                              ),
                                            }.withoutNulls,
                                            extra: <String, dynamic>{
                                              'chatRef': _model.chatOption2,
                                            },
                                          );
                                        } else {
                                          _model.addToChatUsersList(
                                              currentUserReference!);
                                          _model.addToChatUsersList(
                                              widget!.userRef!);
                                          // newChat

                                          var chatsRecordReference =
                                              ChatsRecord.collection.doc();
                                          await chatsRecordReference.set({
                                            ...createChatsRecordData(
                                              userA: currentUserReference,
                                              userB: widget!.userRef,
                                              lastMessage: '',
                                              lastMessageTime:
                                                  getCurrentTimestamp,
                                              lastMessageSentBy:
                                                  currentUserReference,
                                              groupChatId:
                                                  random_data.randomInteger(
                                                      1000000, 9999999),
                                            ),
                                            ...mapToFirestore(
                                              {
                                                'users': _model.chatUsersList,
                                              },
                                            ),
                                          });
                                          _model.newChatThread =
                                              ChatsRecord.getDocumentFromData({
                                            ...createChatsRecordData(
                                              userA: currentUserReference,
                                              userB: widget!.userRef,
                                              lastMessage: '',
                                              lastMessageTime:
                                                  getCurrentTimestamp,
                                              lastMessageSentBy:
                                                  currentUserReference,
                                              groupChatId:
                                                  random_data.randomInteger(
                                                      1000000, 9999999),
                                            ),
                                            ...mapToFirestore(
                                              {
                                                'users': _model.chatUsersList,
                                              },
                                            ),
                                          }, chatsRecordReference);
                                          if (Navigator.of(context).canPop()) {
                                            context.pop();
                                          }
                                          context.pushNamed(
                                            ChatDetailsWidget.routeName,
                                            queryParameters: {
                                              'chatRef': serializeParam(
                                                _model.newChatThread,
                                                ParamType.Document,
                                              ),
                                            }.withoutNulls,
                                            extra: <String, dynamic>{
                                              'chatRef': _model.newChatThread,
                                            },
                                          );
                                        }
                                      }
                                    }

                                    safeSetState(() {});
                                  },
                                  text: valueOrDefault<String>(
                                    currentUserReference ==
                                            profileUserRecord.reference
                                        ? 'Partilhar perfil'
                                        : 'Mensagem',
                                    'Mensagem',
                                  ),
                                  options: FFButtonOptions(
                                    height: 40.0,
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        16.0, 0.0, 16.0, 0.0),
                                    iconPadding: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 0.0, 0.0, 0.0),
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    textStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .override(
                                          fontFamily: 'Poppins',
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          fontSize: 14.0,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.normal,
                                        ),
                                    elevation: 0.0,
                                    borderSide: BorderSide(
                                      color: Color(0xFF8DC6BF),
                                    ),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                ),
                                FlutterFlowIconButton(
                                  borderColor: Color(0xFF8DC6BF),
                                  borderRadius: 8.0,
                                  buttonSize: 40.0,
                                  fillColor: _model.newPostFlag == true
                                      ? Color(0xFF8DC6BF)
                                      : FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                  icon: Icon(
                                    Icons.add,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24.0,
                                  ),
                                  onPressed: () async {
                                    await showModalBottomSheet(
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      context: context,
                                      builder: (context) {
                                        return GestureDetector(
                                          onTap: () {
                                            FocusScope.of(context).unfocus();
                                            FocusManager.instance.primaryFocus
                                                ?.unfocus();
                                          },
                                          child: Padding(
                                            padding: MediaQuery.viewInsetsOf(
                                                context),
                                            child: Container(
                                              height: MediaQuery.sizeOf(context)
                                                      .height *
                                                  1.0,
                                              child: NewPostOverlayWidget(
                                                userType:
                                                    profileUserRecord.type,
                                                userRef:
                                                    profileUserRecord.reference,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ).then((value) => safeSetState(() {}));
                                  },
                                ),
                              ],
                            ),
                          ),
                          if (_model.editProfileFlag == false)
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  if (profileUserRecord.type == UserType.Both) {
                                    return Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          1.0,
                                      height: double.infinity,
                                      child: Stack(
                                        children: [
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    0.0, 20.0, 0.0, 0.0),
                                            child: PageView(
                                              controller:
                                                  _model.pageViewController1 ??=
                                                      PageController(
                                                          initialPage: 0),
                                              onPageChanged: (_) =>
                                                  safeSetState(() {}),
                                              scrollDirection: Axis.horizontal,
                                              children: [
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfilePostsModel1,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  updateOnChange: true,
                                                  child: UserProfilePostsWidget(
                                                    userRef: profileUserRecord
                                                        .reference,
                                                  ),
                                                ),
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfileAdsModel1,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: UserProfileAdsWidget(
                                                    userRef: profileUserRecord
                                                        .reference,
                                                  ),
                                                ),
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfileDescriptionModel1,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child:
                                                      UserProfileDescriptionWidget(
                                                    userDocument:
                                                        profileUserRecord,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Align(
                                            alignment:
                                                AlignmentDirectional(0.0, -1.0),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      0.0, 16.0, 0.0, 0.0),
                                              child: smooth_page_indicator
                                                  .SmoothPageIndicator(
                                                controller: _model
                                                        .pageViewController1 ??=
                                                    PageController(
                                                        initialPage: 0),
                                                count: 3,
                                                axisDirection: Axis.horizontal,
                                                onDotClicked: (i) async {
                                                  await _model
                                                      .pageViewController1!
                                                      .animateToPage(
                                                    i,
                                                    duration: Duration(
                                                        milliseconds: 500),
                                                    curve: Curves.ease,
                                                  );
                                                  safeSetState(() {});
                                                },
                                                effect: smooth_page_indicator
                                                    .SlideEffect(
                                                  spacing: 8.0,
                                                  radius: 8.0,
                                                  dotWidth: 8.0,
                                                  dotHeight: 8.0,
                                                  dotColor: FlutterFlowTheme.of(
                                                          context)
                                                      .accent1,
                                                  activeDotColor:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .primary,
                                                  paintStyle:
                                                      PaintingStyle.fill,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else if (profileUserRecord.type ==
                                      UserType.Buyer) {
                                    return Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          1.0,
                                      height: double.infinity,
                                      child: Stack(
                                        children: [
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    0.0, 20.0, 0.0, 0.0),
                                            child: PageView(
                                              controller:
                                                  _model.pageViewController2 ??=
                                                      PageController(
                                                          initialPage: 0),
                                              onPageChanged: (_) =>
                                                  safeSetState(() {}),
                                              scrollDirection: Axis.horizontal,
                                              children: [
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfileAdsModel2,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: UserProfileAdsWidget(
                                                    userRef: profileUserRecord
                                                        .reference,
                                                  ),
                                                ),
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfileDescriptionModel2,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child:
                                                      UserProfileDescriptionWidget(
                                                    userDocument:
                                                        profileUserRecord,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Align(
                                            alignment:
                                                AlignmentDirectional(0.0, -1.0),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      0.0, 16.0, 0.0, 0.0),
                                              child: smooth_page_indicator
                                                  .SmoothPageIndicator(
                                                controller: _model
                                                        .pageViewController2 ??=
                                                    PageController(
                                                        initialPage: 0),
                                                count: 2,
                                                axisDirection: Axis.horizontal,
                                                onDotClicked: (i) async {
                                                  await _model
                                                      .pageViewController2!
                                                      .animateToPage(
                                                    i,
                                                    duration: Duration(
                                                        milliseconds: 500),
                                                    curve: Curves.ease,
                                                  );
                                                  safeSetState(() {});
                                                },
                                                effect: smooth_page_indicator
                                                    .SlideEffect(
                                                  spacing: 8.0,
                                                  radius: 8.0,
                                                  dotWidth: 8.0,
                                                  dotHeight: 8.0,
                                                  dotColor: FlutterFlowTheme.of(
                                                          context)
                                                      .accent1,
                                                  activeDotColor:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .primary,
                                                  paintStyle:
                                                      PaintingStyle.fill,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          1.0,
                                      height: double.infinity,
                                      child: Stack(
                                        children: [
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    0.0, 20.0, 0.0, 0.0),
                                            child: PageView(
                                              controller:
                                                  _model.pageViewController3 ??=
                                                      PageController(
                                                          initialPage: 0),
                                              onPageChanged: (_) =>
                                                  safeSetState(() {}),
                                              scrollDirection: Axis.horizontal,
                                              children: [
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfilePostsModel2,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  updateOnChange: true,
                                                  child: UserProfilePostsWidget(
                                                    userRef: profileUserRecord
                                                        .reference,
                                                  ),
                                                ),
                                                wrapWithModel(
                                                  model: _model
                                                      .userProfileDescriptionModel3,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child:
                                                      UserProfileDescriptionWidget(
                                                    userDocument:
                                                        profileUserRecord,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Align(
                                            alignment:
                                                AlignmentDirectional(0.0, -1.0),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      0.0, 16.0, 0.0, 0.0),
                                              child: smooth_page_indicator
                                                  .SmoothPageIndicator(
                                                controller: _model
                                                        .pageViewController3 ??=
                                                    PageController(
                                                        initialPage: 0),
                                                count: 2,
                                                axisDirection: Axis.horizontal,
                                                onDotClicked: (i) async {
                                                  await _model
                                                      .pageViewController3!
                                                      .animateToPage(
                                                    i,
                                                    duration: Duration(
                                                        milliseconds: 500),
                                                    curve: Curves.ease,
                                                  );
                                                  safeSetState(() {});
                                                },
                                                effect: smooth_page_indicator
                                                    .SlideEffect(
                                                  spacing: 8.0,
                                                  radius: 8.0,
                                                  dotWidth: 8.0,
                                                  dotHeight: 8.0,
                                                  dotColor: FlutterFlowTheme.of(
                                                          context)
                                                      .accent1,
                                                  activeDotColor:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .primary,
                                                  paintStyle:
                                                      PaintingStyle.fill,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          if (_model.editProfileFlag == true)
                            Expanded(
                              child: SingleChildScrollView(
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
                                              'Descrição',
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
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
                                                controller: _model
                                                        .descriptionTextController ??=
                                                    TextEditingController(
                                                  text: profileUserRecord
                                                      .description,
                                                ),
                                                focusNode:
                                                    _model.descriptionFocusNode,
                                                autofocus: false,
                                                textInputAction:
                                                    TextInputAction.next,
                                                obscureText: false,
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  labelStyle: FlutterFlowTheme
                                                          .of(context)
                                                      .labelMedium
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        letterSpacing: 0.0,
                                                      ),
                                                  hintStyle: FlutterFlowTheme
                                                          .of(context)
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
                                                  errorBorder:
                                                      OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color:
                                                          FlutterFlowTheme.of(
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
                                                      color:
                                                          FlutterFlowTheme.of(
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
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .primaryBackground,
                                                ),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .override(
                                                          fontFamily: 'Poppins',
                                                          letterSpacing: 0.0,
                                                        ),
                                                maxLines: 10,
                                                cursorColor:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryText,
                                                enableInteractiveSelection:
                                                    true,
                                                validator: _model
                                                    .descriptionTextControllerValidator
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
                                              'Localização',
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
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
                                              safeSetState(() => _model
                                                  .placePickerValue = place);
                                            },
                                            defaultText:
                                                'Seleciona a tua localização',
                                            icon: Icon(
                                              Icons.place,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primary,
                                              size: 16.0,
                                            ),
                                            buttonOptions: FFButtonOptions(
                                              width: MediaQuery.sizeOf(context)
                                                      .width *
                                                  0.8,
                                              height: 45.0,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryBackground,
                                              textStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .titleSmall
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primary,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                      ),
                                              elevation: 0.0,
                                              borderSide: BorderSide(
                                                color: Color(0xFF8DC6BF),
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if ((currentUserDocument?.type ==
                                            UserType.Artist) ||
                                        (currentUserDocument?.type ==
                                            UserType.Both))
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
                                              MediaQuery.sizeOf(context)
                                                      .height *
                                                  0.05,
                                              0.0,
                                            )),
                                        child: AuthUserStreamWidget(
                                          builder: (context) => Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Text(
                                                  'Estilos',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: StreamBuilder<
                                                    List<MusicStylesRecord>>(
                                                  stream:
                                                      queryMusicStylesRecord(),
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
                                                      width: MediaQuery.sizeOf(
                                                                  context)
                                                              .width *
                                                          0.8,
                                                      child:
                                                          Autocomplete<String>(
                                                        initialValue:
                                                            TextEditingValue(),
                                                        optionsBuilder:
                                                            (textEditingValue) {
                                                          if (textEditingValue
                                                                  .text ==
                                                              '') {
                                                            return const Iterable<
                                                                String>.empty();
                                                          }
                                                          return musicStylesMusicStylesRecordList
                                                              .map(
                                                                  (e) => e.name)
                                                              .toList()
                                                              .where((option) {
                                                            final lowercaseOption =
                                                                option
                                                                    .toLowerCase();
                                                            return lowercaseOption
                                                                .contains(
                                                                    textEditingValue
                                                                        .text
                                                                        .toLowerCase());
                                                          });
                                                        },
                                                        optionsViewBuilder:
                                                            (context,
                                                                onSelected,
                                                                options) {
                                                          return AutocompleteOptionsList(
                                                            textFieldKey: _model
                                                                .musicStylesKey,
                                                            textController: _model
                                                                .musicStylesTextController!,
                                                            options: options
                                                                .toList(),
                                                            onSelected:
                                                                onSelected,
                                                            textStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      fontFamily:
                                                                          'Poppins',
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .primary,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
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
                                                            maxHeight: 200.0,
                                                          );
                                                        },
                                                        onSelected:
                                                            (String selection) {
                                                          safeSetState(() =>
                                                              _model.musicStylesSelectedOption =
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
                                                                    (_model.musicStylesTextController.text !=
                                                                            null &&
                                                                        _model.musicStylesTextController.text !=
                                                                            '')) {
                                                                  safeSetState(
                                                                      () {
                                                                    _model.simpleSearchResults1 =
                                                                        TextSearch(
                                                                      musicStylesMusicStylesRecordList
                                                                          .map(
                                                                            (record) =>
                                                                                TextSearchItem.fromTerms(record, [
                                                                              record.name!
                                                                            ]),
                                                                          )
                                                                          .toList(),
                                                                    )
                                                                            .search(_model
                                                                                .musicStylesTextController.text)
                                                                            .map((r) =>
                                                                                r.object)
                                                                            .toList();
                                                                    ;
                                                                  });
                                                                  if (_model
                                                                          .musicStylesList
                                                                          .where((e) =>
                                                                              _model.simpleSearchResults1.firstOrNull?.name ==
                                                                              e.name)
                                                                          .toList()
                                                                          .firstOrNull ==
                                                                      null) {
                                                                    _model.addToMusicStylesList(musicStylesMusicStylesRecordList
                                                                        .where((e) =>
                                                                            _model.simpleSearchResults1.firstOrNull?.name ==
                                                                            e.name)
                                                                        .toList()
                                                                        .firstOrNull!);
                                                                    safeSetState(
                                                                        () {});
                                                                    safeSetState(
                                                                        () {
                                                                      _model
                                                                          .musicStylesTextController
                                                                          ?.clear();
                                                                    });
                                                                  } else {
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
                                                            key: _model
                                                                .musicStylesKey,
                                                            controller:
                                                                textEditingController,
                                                            focusNode:
                                                                focusNode,
                                                            onEditingComplete:
                                                                onEditingComplete,
                                                            onChanged: (_) =>
                                                                EasyDebounce
                                                                    .debounce(
                                                              '_model.musicStylesTextController',
                                                              Duration(
                                                                  milliseconds:
                                                                      2000),
                                                              () =>
                                                                  safeSetState(
                                                                      () {}),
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
                                                                            _model.musicStylesSelectedOption ==
                                                                            e.name)
                                                                        .toList()
                                                                        .firstOrNull ==
                                                                    null) {
                                                                  _model.addToMusicStylesList(musicStylesMusicStylesRecordList
                                                                      .where((e) =>
                                                                          _model
                                                                              .musicStylesSelectedOption ==
                                                                          e.name)
                                                                      .toList()
                                                                      .firstOrNull!);
                                                                  safeSetState(
                                                                      () {});
                                                                  safeSetState(
                                                                      () {
                                                                    _model
                                                                        .musicStylesTextController
                                                                        ?.clear();
                                                                  });
                                                                } else {
                                                                  return;
                                                                }
                                                              } else {
                                                                await showDialog(
                                                                  context:
                                                                      context,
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
                                                                              Navigator.pop(alertDialogContext),
                                                                          child:
                                                                              Text('Ok'),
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
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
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
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .error,
                                                                  width: 1.0,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                              ),
                                                              filled: true,
                                                              fillColor: FlutterFlowTheme
                                                                      .of(context)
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
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .clear,
                                                                        size:
                                                                            22,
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
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                            cursorColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryText,
                                                            enableInteractiveSelection:
                                                                true,
                                                            validator: _model
                                                                .musicStylesTextControllerValidator
                                                                .asValidator(
                                                                    context),
                                                          );
                                                        },
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(
                                                          0.0,
                                                          valueOrDefault<
                                                              double>(
                                                            MediaQuery.sizeOf(
                                                                        context)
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
                                                            WrapCrossAlignment
                                                                .start,
                                                        direction:
                                                            Axis.horizontal,
                                                        runAlignment:
                                                            WrapAlignment.start,
                                                        verticalDirection:
                                                            VerticalDirection
                                                                .down,
                                                        clipBehavior: Clip.none,
                                                        children: List.generate(
                                                            musicStylesWrapTags
                                                                .length,
                                                            (musicStylesWrapTagsIndex) {
                                                          final musicStylesWrapTagsItem =
                                                              musicStylesWrapTags[
                                                                  musicStylesWrapTagsIndex];
                                                          return Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Color(
                                                                  0xFFE8E0DD),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          14.0),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Padding(
                                                                  padding: EdgeInsetsDirectional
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
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyLarge
                                                                        .override(
                                                                          fontFamily:
                                                                              'Poppins',
                                                                          color:
                                                                              Color(0xFF898582),
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                        ),
                                                                  ),
                                                                ),
                                                                FlutterFlowIconButton(
                                                                  borderRadius:
                                                                      8.0,
                                                                  buttonSize:
                                                                      30.0,
                                                                  icon: Icon(
                                                                    Icons
                                                                        .close_rounded,
                                                                    color: Color(
                                                                        0xFF898582),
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
                                      ),
                                    if ((currentUserDocument?.type ==
                                            UserType.Artist) ||
                                        (currentUserDocument?.type ==
                                            UserType.Both))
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
                                              MediaQuery.sizeOf(context)
                                                      .height *
                                                  0.05,
                                              0.0,
                                            )),
                                        child: AuthUserStreamWidget(
                                          builder: (context) => Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Text(
                                                  'Instrumentos',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: StreamBuilder<
                                                    List<InstrumentsRecord>>(
                                                  stream:
                                                      queryInstrumentsRecord(),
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
                                                        instrumentsInstrumentsRecordList =
                                                        snapshot.data!;

                                                    return Container(
                                                      width: MediaQuery.sizeOf(
                                                                  context)
                                                              .width *
                                                          0.8,
                                                      child:
                                                          Autocomplete<String>(
                                                        initialValue:
                                                            TextEditingValue(),
                                                        optionsBuilder:
                                                            (textEditingValue) {
                                                          if (textEditingValue
                                                                  .text ==
                                                              '') {
                                                            return const Iterable<
                                                                String>.empty();
                                                          }
                                                          return instrumentsInstrumentsRecordList
                                                              .map(
                                                                  (e) => e.name)
                                                              .toList()
                                                              .where((option) {
                                                            final lowercaseOption =
                                                                option
                                                                    .toLowerCase();
                                                            return lowercaseOption
                                                                .contains(
                                                                    textEditingValue
                                                                        .text
                                                                        .toLowerCase());
                                                          });
                                                        },
                                                        optionsViewBuilder:
                                                            (context,
                                                                onSelected,
                                                                options) {
                                                          return AutocompleteOptionsList(
                                                            textFieldKey: _model
                                                                .instrumentsKey,
                                                            textController: _model
                                                                .instrumentsTextController!,
                                                            options: options
                                                                .toList(),
                                                            onSelected:
                                                                onSelected,
                                                            textStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      fontFamily:
                                                                          'Poppins',
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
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
                                                            maxHeight: 200.0,
                                                          );
                                                        },
                                                        onSelected:
                                                            (String selection) {
                                                          safeSetState(() =>
                                                              _model.instrumentsSelectedOption =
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
                                                          _model.instrumentsFocusNode =
                                                              focusNode;
                                                          if (!instrumentsFocusListenerRegistered) {
                                                            instrumentsFocusListenerRegistered =
                                                                true;
                                                            _model
                                                                .instrumentsFocusNode!
                                                                .addListener(
                                                              () async {
                                                                if ((_model.instrumentsTextController
                                                                            .text ==
                                                                        _model
                                                                            .instrumentsSelectedOption) &&
                                                                    (_model.instrumentsTextController.text !=
                                                                            null &&
                                                                        _model.instrumentsTextController.text !=
                                                                            '')) {
                                                                  safeSetState(
                                                                      () {
                                                                    _model.simpleSearchResults2 =
                                                                        TextSearch(
                                                                      instrumentsInstrumentsRecordList
                                                                          .map(
                                                                            (record) =>
                                                                                TextSearchItem.fromTerms(record, [
                                                                              record.name!
                                                                            ]),
                                                                          )
                                                                          .toList(),
                                                                    )
                                                                            .search(_model
                                                                                .instrumentsTextController.text)
                                                                            .map((r) =>
                                                                                r.object)
                                                                            .toList();
                                                                    ;
                                                                  });
                                                                  if (_model
                                                                          .instrumentsList
                                                                          .where((e) =>
                                                                              e.name ==
                                                                              _model.simpleSearchResults2.firstOrNull?.name)
                                                                          .toList()
                                                                          .firstOrNull ==
                                                                      null) {
                                                                    _model.addToInstrumentsList(instrumentsInstrumentsRecordList
                                                                        .where((e) =>
                                                                            e.name ==
                                                                            _model.simpleSearchResults2.firstOrNull?.name)
                                                                        .toList()
                                                                        .firstOrNull!);
                                                                    safeSetState(
                                                                        () {});
                                                                    safeSetState(
                                                                        () {
                                                                      _model
                                                                          .instrumentsTextController
                                                                          ?.clear();
                                                                    });
                                                                  } else {
                                                                    return;
                                                                  }
                                                                } else {
                                                                  return;
                                                                }
                                                              },
                                                            );
                                                          }
                                                          _model.instrumentsTextController =
                                                              textEditingController;
                                                          return TextFormField(
                                                            key: _model
                                                                .instrumentsKey,
                                                            controller:
                                                                textEditingController,
                                                            focusNode:
                                                                focusNode,
                                                            onEditingComplete:
                                                                onEditingComplete,
                                                            onChanged: (_) =>
                                                                EasyDebounce
                                                                    .debounce(
                                                              '_model.instrumentsTextController',
                                                              Duration(
                                                                  milliseconds:
                                                                      2000),
                                                              () =>
                                                                  safeSetState(
                                                                      () {}),
                                                            ),
                                                            onFieldSubmitted:
                                                                (_) async {
                                                              if ((_model.instrumentsTextController
                                                                          .text ==
                                                                      _model
                                                                          .instrumentsSelectedOption) &&
                                                                  (_model.instrumentsTextController
                                                                              .text !=
                                                                          null &&
                                                                      _model.instrumentsTextController
                                                                              .text !=
                                                                          '')) {
                                                                if (_model
                                                                        .instrumentsList
                                                                        .where((e) =>
                                                                            e.name ==
                                                                            _model.instrumentsSelectedOption)
                                                                        .toList()
                                                                        .firstOrNull ==
                                                                    null) {
                                                                  _model.addToInstrumentsList(instrumentsInstrumentsRecordList
                                                                      .where((e) =>
                                                                          e.name ==
                                                                          _model
                                                                              .instrumentsSelectedOption)
                                                                      .toList()
                                                                      .firstOrNull!);
                                                                  safeSetState(
                                                                      () {});
                                                                  safeSetState(
                                                                      () {
                                                                    _model
                                                                        .instrumentsTextController
                                                                        ?.clear();
                                                                  });
                                                                } else {
                                                                  return;
                                                                }
                                                              } else {
                                                                await showDialog(
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (alertDialogContext) {
                                                                    return AlertDialog(
                                                                      title: Text(
                                                                          'Erro:'),
                                                                      content: Text(
                                                                          'Instrumento não encontrado.'),
                                                                      actions: [
                                                                        TextButton(
                                                                          onPressed: () =>
                                                                              Navigator.pop(alertDialogContext),
                                                                          child:
                                                                              Text('Ok'),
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
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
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
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .error,
                                                                  width: 1.0,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                              ),
                                                              filled: true,
                                                              fillColor: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primaryBackground,
                                                              suffixIcon: _model
                                                                      .instrumentsTextController!
                                                                      .text
                                                                      .isNotEmpty
                                                                  ? InkWell(
                                                                      onTap:
                                                                          () async {
                                                                        _model
                                                                            .instrumentsTextController
                                                                            ?.clear();
                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .clear,
                                                                        size:
                                                                            22,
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
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                            cursorColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryText,
                                                            enableInteractiveSelection:
                                                                true,
                                                            validator: _model
                                                                .instrumentsTextControllerValidator
                                                                .asValidator(
                                                                    context),
                                                          );
                                                        },
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(
                                                          0.0,
                                                          valueOrDefault<
                                                              double>(
                                                            MediaQuery.sizeOf(
                                                                        context)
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
                                                            WrapCrossAlignment
                                                                .start,
                                                        direction:
                                                            Axis.horizontal,
                                                        runAlignment:
                                                            WrapAlignment.start,
                                                        verticalDirection:
                                                            VerticalDirection
                                                                .down,
                                                        clipBehavior: Clip.none,
                                                        children: List.generate(
                                                            intrumentsWrapTags
                                                                .length,
                                                            (intrumentsWrapTagsIndex) {
                                                          final intrumentsWrapTagsItem =
                                                              intrumentsWrapTags[
                                                                  intrumentsWrapTagsIndex];
                                                          return Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Color(
                                                                  0xFFE8E0DD),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          14.0),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Padding(
                                                                  padding: EdgeInsetsDirectional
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
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyLarge
                                                                        .override(
                                                                          fontFamily:
                                                                              'Poppins',
                                                                          color:
                                                                              Color(0xFF898582),
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                        ),
                                                                  ),
                                                                ),
                                                                FlutterFlowIconButton(
                                                                  borderRadius:
                                                                      8.0,
                                                                  buttonSize:
                                                                      30.0,
                                                                  icon: Icon(
                                                                    Icons
                                                                        .close_rounded,
                                                                    color: Color(
                                                                        0xFF898582),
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
                                      ),
                                    if ((currentUserDocument?.type ==
                                            UserType.Artist) ||
                                        (currentUserDocument?.type ==
                                            UserType.Both))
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
                                              MediaQuery.sizeOf(context)
                                                      .height *
                                                  0.05,
                                              0.0,
                                            )),
                                        child: AuthUserStreamWidget(
                                          builder: (context) => Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Text(
                                                  'Reportório',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Poppins',
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Container(
                                                  width:
                                                      MediaQuery.sizeOf(context)
                                                              .width *
                                                          0.8,
                                                  child: TextFormField(
                                                    controller: _model
                                                        .repertoireTextController,
                                                    focusNode: _model
                                                        .repertoireFocusNode,
                                                    onChanged: (_) =>
                                                        EasyDebounce.debounce(
                                                      '_model.repertoireTextController',
                                                      Duration(
                                                          milliseconds: 2000),
                                                      () => safeSetState(() {}),
                                                    ),
                                                    onFieldSubmitted:
                                                        (_) async {
                                                      if (_model.repertoireTextController
                                                                  .text !=
                                                              null &&
                                                          _model.repertoireTextController
                                                                  .text !=
                                                              '') {
                                                        if (_model
                                                                .repertoireList
                                                                .contains(_model
                                                                    .repertoireTextController
                                                                    .text) ==
                                                            false) {
                                                          _model.addToRepertoireList(
                                                              _model
                                                                  .repertoireTextController
                                                                  .text);
                                                          safeSetState(() {});
                                                          safeSetState(() {
                                                            _model
                                                                .repertoireTextController
                                                                ?.clear();
                                                          });
                                                        } else {
                                                          return;
                                                        }
                                                      } else {
                                                        await showDialog(
                                                          context: context,
                                                          builder:
                                                              (alertDialogContext) {
                                                            return AlertDialog(
                                                              title:
                                                                  Text('Erro:'),
                                                              content: Text(
                                                                  'Nome da música em falta.'),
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
                                                    textInputAction:
                                                        TextInputAction.done,
                                                    obscureText: false,
                                                    decoration: InputDecoration(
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
                                                        borderSide: BorderSide(
                                                          color:
                                                              Color(0xFF8DC6BF),
                                                          width: 1.0,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                          color:
                                                              Color(0xFFFCBC65),
                                                          width: 1.0,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                      errorBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .error,
                                                          width: 1.0,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                      focusedErrorBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .error,
                                                          width: 1.0,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                      filled: true,
                                                      fillColor:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryBackground,
                                                      suffixIcon: _model
                                                              .repertoireTextController!
                                                              .text
                                                              .isNotEmpty
                                                          ? InkWell(
                                                              onTap: () async {
                                                                _model
                                                                    .repertoireTextController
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
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMedium
                                                        .override(
                                                          fontFamily: 'Poppins',
                                                          letterSpacing: 0.0,
                                                        ),
                                                    cursorColor:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .primaryText,
                                                    enableInteractiveSelection:
                                                        true,
                                                    validator: _model
                                                        .repertoireTextControllerValidator
                                                        .asValidator(context),
                                                  ),
                                                ),
                                              ),
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    -1.0, 0.0),
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(
                                                          0.0,
                                                          valueOrDefault<
                                                              double>(
                                                            MediaQuery.sizeOf(
                                                                        context)
                                                                    .height *
                                                                0.015,
                                                            0.0,
                                                          ),
                                                          0.0,
                                                          0.0),
                                                  child: Builder(
                                                    builder: (context) {
                                                      final repertoireWrapTags =
                                                          _model.repertoireList
                                                              .toList();

                                                      return Wrap(
                                                        spacing: 5.0,
                                                        runSpacing: 5.0,
                                                        alignment:
                                                            WrapAlignment.start,
                                                        crossAxisAlignment:
                                                            WrapCrossAlignment
                                                                .start,
                                                        direction:
                                                            Axis.horizontal,
                                                        runAlignment:
                                                            WrapAlignment.start,
                                                        verticalDirection:
                                                            VerticalDirection
                                                                .down,
                                                        clipBehavior: Clip.none,
                                                        children: List.generate(
                                                            repertoireWrapTags
                                                                .length,
                                                            (repertoireWrapTagsIndex) {
                                                          final repertoireWrapTagsItem =
                                                              repertoireWrapTags[
                                                                  repertoireWrapTagsIndex];
                                                          return Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Color(
                                                                  0xFFE8E0DD),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          14.0),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Padding(
                                                                  padding: EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          5.0,
                                                                          0.0,
                                                                          0.0,
                                                                          0.0),
                                                                  child: Text(
                                                                    valueOrDefault<
                                                                        String>(
                                                                      repertoireWrapTagsItem,
                                                                      'Error',
                                                                    ).maybeHandleOverflow(
                                                                      maxChars:
                                                                          20,
                                                                      replacement:
                                                                          '…',
                                                                    ),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyLarge
                                                                        .override(
                                                                          fontFamily:
                                                                              'Poppins',
                                                                          color:
                                                                              Color(0xFF898582),
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                        ),
                                                                  ),
                                                                ),
                                                                FlutterFlowIconButton(
                                                                  borderRadius:
                                                                      8.0,
                                                                  buttonSize:
                                                                      30.0,
                                                                  icon: Icon(
                                                                    Icons
                                                                        .close_rounded,
                                                                    color: Color(
                                                                        0xFF898582),
                                                                    size: 14.0,
                                                                  ),
                                                                  onPressed:
                                                                      () async {
                                                                    _model.removeFromRepertoireList(
                                                                        repertoireWrapTagsItem);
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
                                      ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0,
                                          0.0,
                                          0.0,
                                          valueOrDefault<double>(
                                            MediaQuery.sizeOf(context).height *
                                                0.05,
                                            0.0,
                                          )),
                                      child: FFButtonWidget(
                                        onPressed: () async {
                                          _model.updateUserLocationStruct(
                                            (e) => e
                                              ..name =
                                                  _model.placePickerValue.name
                                              ..address = _model
                                                  .placePickerValue.address
                                              ..city =
                                                  _model.placePickerValue.city
                                              ..state =
                                                  _model.placePickerValue.state
                                              ..country = _model
                                                  .placePickerValue.country
                                              ..zipCode = _model
                                                  .placePickerValue.zipCode
                                              ..latlng = _model
                                                  .placePickerValue.latLng,
                                          );
                                          safeSetState(() {});

                                          await currentUserReference!
                                              .update(createUserRecordData(
                                            description: _model
                                                .descriptionTextController.text,
                                            location: updateLocationStruct(
                                              _model.userLocation,
                                              clearUnsetFields: false,
                                            ),
                                          ));
                                          if (currentUserDocument?.type !=
                                              UserType.Buyer) {
                                            _model.artistProfileUpdate =
                                                await queryArtistRecordOnce(
                                              parent: currentUserReference,
                                              singleRecord: true,
                                            ).then((s) => s.firstOrNull);

                                            await _model
                                                .artistProfileUpdate!.reference
                                                .update({
                                              ...mapToFirestore(
                                                {
                                                  'instruments': _model
                                                      .instrumentsList
                                                      .map((e) => e.reference)
                                                      .toList(),
                                                  'musicStyles': _model
                                                      .musicStylesList
                                                      .map((e) => e.reference)
                                                      .toList(),
                                                  'repertoire':
                                                      _model.repertoireList,
                                                },
                                              ),
                                            });
                                          }
                                          _model.editProfileFlag = false;
                                          safeSetState(() {});

                                          safeSetState(() {});
                                        },
                                        text: 'Guardar alterações',
                                        options: FFButtonOptions(
                                          height: 40.0,
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  16.0, 0.0, 16.0, 0.0),
                                          iconPadding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  0.0, 0.0, 0.0, 0.0),
                                          color: FlutterFlowTheme.of(context)
                                              .tertiary,
                                          textStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmall
                                                  .override(
                                                    fontFamily: 'Poppins',
                                                    color: Colors.white,
                                                    letterSpacing: 0.0,
                                                    fontWeight:
                                                        FontWeight.normal,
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
                            ),
                        ],
                      ),
                    ),
                  ],
                ).animateOnPageLoad(animationsMap['stackOnPageLoadAnimation']!),
              ),
            ),
          ),
        );
      },
    );
  }
}
