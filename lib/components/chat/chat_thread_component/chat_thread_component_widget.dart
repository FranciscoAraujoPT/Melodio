import '/auth/api_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/chat/chat_annex_item/chat_annex_item_widget.dart';
import '/components/chat/chat_thread_update/chat_thread_update_widget.dart';
import '/components/empty_states/empty_state_no_chat_messages/empty_state_no_chat_messages_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_media_display.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_video_player.dart';
import '/custom_code/actions/index.dart' as actions;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import '/backend/storage/storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'chat_thread_component_model.dart';
export 'chat_thread_component_model.dart';

class ChatThreadComponentWidget extends StatefulWidget {
  const ChatThreadComponentWidget({
    super.key,
    this.chatRef,
  });

  final ChatsRecord? chatRef;

  @override
  State<ChatThreadComponentWidget> createState() =>
      _ChatThreadComponentWidgetState();
}

class _ChatThreadComponentWidgetState extends State<ChatThreadComponentWidget> {
  late ChatThreadComponentModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ChatThreadComponentModel());

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          0.0,
          0.0,
          0.0,
          valueOrDefault<double>(
            MediaQuery.sizeOf(context).height * 0.075,
            0.0,
          )),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: StreamBuilder<List<ChatMessagesRecord>>(
                stream: queryChatMessagesRecord(
                  queryBuilder: (chatMessagesRecord) => chatMessagesRecord
                      .where(
                        'chat',
                        isEqualTo: widget.chatRef?.reference,
                      )
                      .orderBy('timestamp', descending: true),
                  limit: 200,
                )..listen((snapshot) {
                    List<ChatMessagesRecord> listViewChatMessagesRecordList =
                        snapshot;
                    if (_model.listViewPreviousSnapshot != null &&
                        !const ListEquality(
                                ChatMessagesRecordDocumentEquality())
                            .equals(listViewChatMessagesRecordList,
                                _model.listViewPreviousSnapshot)) {
                      () async {
                        if (!widget.chatRef!.lastMessageSeenBy
                            .contains(currentUserReference)) {
                          await widget.chatRef!.reference.update({
                            ...mapToFirestore(
                              {
                                'last_message_seen_by': FieldValue.arrayUnion(
                                    [currentUserReference]),
                              },
                            ),
                          });
                        }

                        safeSetState(() {});
                      }();
                    }
                    _model.listViewPreviousSnapshot = snapshot;
                  }),
                builder: (context, snapshot) {
                  // Customize what your widget looks like when it's loading.
                  if (!snapshot.hasData) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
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
                  List<ChatMessagesRecord> listViewChatMessagesRecordList =
                      snapshot.data!;
                  if (listViewChatMessagesRecordList.isEmpty) {
                    return Center(
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width * 1.0,
                        height: double.infinity,
                        child: EmptyStateNoChatMessagesWidget(),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      0,
                      12.0,
                      0,
                      24.0,
                    ),
                    reverse: true,
                    scrollDirection: Axis.vertical,
                    itemCount: listViewChatMessagesRecordList.length,
                    itemBuilder: (context, listViewIndex) {
                      final listViewChatMessagesRecord =
                          listViewChatMessagesRecordList[listViewIndex];
                      return Container(
                        width: MediaQuery.sizeOf(context).width * 1.0,
                        decoration: BoxDecoration(),
                        child: wrapWithModel(
                          model: _model.chatThreadUpdateModels.getModel(
                            listViewChatMessagesRecord.reference.id,
                            listViewIndex,
                          ),
                          updateCallback: () => safeSetState(() {}),
                          updateOnChange: true,
                          child: ChatThreadUpdateWidget(
                            key: Key(
                              'Keyiwn_${listViewChatMessagesRecord.reference.id}',
                            ),
                            chatMessagesRef: listViewChatMessagesRecord,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 3.0,
                    color: Color(0x33000000),
                    offset: Offset(
                      0.0,
                      -2.0,
                    ),
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  if (_model.imagesUploaded.firstOrNull != null &&
                      _model.imagesUploaded.firstOrNull != '')
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 12.0, 0.0, 0.0),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FlutterFlowMediaDisplay(
                                    path: _model.imagesUploaded.firstOrNull!,
                                    imageBuilder: (path) => ClipRRect(
                                      borderRadius: BorderRadius.circular(8.0),
                                      child: CachedNetworkImage(
                                        fadeInDuration:
                                            Duration(milliseconds: 500),
                                        fadeOutDuration:
                                            Duration(milliseconds: 500),
                                        imageUrl: path,
                                        width: 120.0,
                                        height: 100.0,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    videoPlayerBuilder: (path) =>
                                        FlutterFlowVideoPlayer(
                                      path: path,
                                      width: 300.0,
                                      autoPlay: false,
                                      looping: true,
                                      showControls: true,
                                      allowFullScreen: true,
                                      allowPlaybackSpeedMenu: false,
                                    ),
                                  ),
                                  Align(
                                    alignment: AlignmentDirectional(-1.0, -1.0),
                                    child: FlutterFlowIconButton(
                                      borderColor:
                                          FlutterFlowTheme.of(context).error,
                                      borderRadius: 20.0,
                                      borderWidth: 2.0,
                                      buttonSize: 40.0,
                                      fillColor: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        size: 24.0,
                                      ),
                                      onPressed: () async {
                                        final uploaded =
                                            _model.imagesUploaded.firstOrNull;
                                        if (uploaded != null) {
                                          await deleteFileByUrl(uploaded);
                                        }
                                        _model.imagesUploaded = [];
                                        safeSetState(() {});
                                      },
                                    ),
                                  ),
                                ]
                                    .divide(SizedBox(width: 8.0))
                                    .addToStart(SizedBox(width: 16.0))
                                    .addToEnd(SizedBox(width: 16.0)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  Form(
                    key: _model.formKey,
                    autovalidateMode: AutovalidateMode.disabled,
                    child: Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          FlutterFlowIconButton(
                            borderColor: FlutterFlowTheme.of(context).alternate,
                            borderRadius: 60.0,
                            borderWidth: 1.0,
                            buttonSize: 40.0,
                            fillColor: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            icon: Icon(
                              Icons.add_rounded,
                              color: FlutterFlowTheme.of(context).primary,
                              size: 24.0,
                            ),
                            onPressed: () async {
                              var shouldSetState = false;
                              await showModalBottomSheet(
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (context) {
                                  return Padding(
                                    padding: MediaQuery.viewInsetsOf(context),
                                    child: SizedBox(
                                      height:
                                          MediaQuery.sizeOf(context).height *
                                              1.0,
                                      child: ChatAnnexItemWidget(
                                        usersRef: widget.chatRef!.users,
                                      ),
                                    ),
                                  );
                                },
                              ).then((value) => safeSetState(
                                  () => _model.uploadedFile = value));

                              shouldSetState = true;
                              if (_model.uploadedFile?.file != null &&
                                  _model.uploadedFile?.file != '') {
                                _model.fileImageUrl =
                                    await actions.generatePdfThumbnailUrl(
                                  _model.uploadedFile!.file,
                                );
                                shouldSetState = true;
                                _model
                                    .addToImagesUploaded(_model.fileImageUrl!);
                                safeSetState(() {});
                              } else if (_model.uploadedFile?.photo != null &&
                                  _model.uploadedFile?.photo != '') {
                                _model.addToImagesUploaded(
                                    _model.uploadedFile!.photo);
                                safeSetState(() {});
                              } else if (_model.uploadedFile?.video != null &&
                                  _model.uploadedFile?.video != '') {
                                _model.videoImageUrl =
                                    await actions.generateVideoThumbnail(
                                  _model.uploadedFile!.video,
                                );
                                shouldSetState = true;
                                _model
                                    .addToImagesUploaded(_model.videoImageUrl!);
                                safeSetState(() {});
                              } else if (_model.uploadedFile?.audio != null &&
                                  _model.uploadedFile?.audio != '') {
                              } else if (_model.uploadedFile?.proposal !=
                                  null) {
                                _model.addToImagesUploaded(
                                    'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/melodio-102sjt/assets/ya6rtwx2nhtp/no-favorites.png');
                                safeSetState(() {});
                              } else {
                                if (shouldSetState) safeSetState(() {});
                                return;
                              }

                              if (shouldSetState) safeSetState(() {});
                            },
                          ),
                          Expanded(
                            child: Stack(
                              children: [
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      8.0, 0.0, 0.0, 0.0),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: TextFormField(
                                      controller: _model.textController,
                                      focusNode: _model.textFieldFocusNode,
                                      onFieldSubmitted: (_) async {
                                        var shouldSetState = false;
                                        if (_model.formKey.currentState ==
                                                null ||
                                            !_model.formKey.currentState!
                                                .validate()) {
                                          return;
                                        }
                                        if (widget.chatRef!.users.length <=
                                            1) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Não há mais nenhum utilizador na conversa.',
                                                style: TextStyle(
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryBackground,
                                                ),
                                              ),
                                              duration:
                                                  Duration(milliseconds: 4000),
                                              backgroundColor: Colors.black,
                                            ),
                                          );
                                          if (shouldSetState) {
                                            safeSetState(() {});
                                          }
                                          return;
                                        }
                                        // newChatMessage

                                        var chatMessagesRecordReference =
                                            ChatMessagesRecord.collection.doc();
                                        await chatMessagesRecordReference
                                            .set(createChatMessagesRecordData(
                                          user: currentUserReference,
                                          chat: widget.chatRef?.reference,
                                          text: _model.textController.text,
                                          timestamp: getCurrentTimestamp,
                                          image: () {
                                            if (_model.uploadedFile?.photo !=
                                                    null &&
                                                _model.uploadedFile?.photo !=
                                                    '') {
                                              return _model.uploadedFile?.photo;
                                            } else if (_model
                                                        .uploadedFile?.file !=
                                                    null &&
                                                _model.uploadedFile?.file !=
                                                    '') {
                                              return _model
                                                  .imagesUploaded.firstOrNull;
                                            } else {
                                              return null;
                                            }
                                          }(),
                                          isNotification: false,
                                          video: _model.uploadedFile?.video,
                                          file: _model.uploadedFile?.file,
                                          proposal: updateProposalStruct(
                                            _model.uploadedFile?.proposal,
                                            clearUnsetFields: false,
                                            create: true,
                                          ),
                                        ));
                                        _model.newChatMessage = ChatMessagesRecord
                                            .getDocumentFromData(
                                                createChatMessagesRecordData(
                                                  user: currentUserReference,
                                                  chat: widget
                                                      .chatRef?.reference,
                                                  text: _model
                                                      .textController.text,
                                                  timestamp:
                                                      getCurrentTimestamp,
                                                  image: () {
                                                    if (_model.uploadedFile
                                                                ?.photo !=
                                                            null &&
                                                        _model.uploadedFile
                                                                ?.photo !=
                                                            '') {
                                                      return _model
                                                          .uploadedFile?.photo;
                                                    } else if (_model
                                                                .uploadedFile
                                                                ?.file !=
                                                            null &&
                                                        _model.uploadedFile
                                                                ?.file !=
                                                            '') {
                                                      return _model
                                                          .imagesUploaded
                                                          .firstOrNull;
                                                    } else {
                                                      return null;
                                                    }
                                                  }(),
                                                  isNotification: false,
                                                  video: _model
                                                      .uploadedFile?.video,
                                                  file:
                                                      _model.uploadedFile?.file,
                                                  proposal:
                                                      updateProposalStruct(
                                                    _model
                                                        .uploadedFile?.proposal,
                                                    clearUnsetFields: false,
                                                    create: true,
                                                  ),
                                                ),
                                                chatMessagesRecordReference);
                                        shouldSetState = true;
                                        // clearUsers
                                        _model.lastSeenBy = [];
                                        // In order to add a single user reference to a list of user references we are adding our current user reference to a page state.
                                        //
                                        // We will then set the value of the user reference list from this page state.
                                        // addMyUserToList
                                        _model.addToLastSeenBy(
                                            currentUserReference!);
                                        // updateChatDocument

                                        await widget.chatRef!.reference
                                            .update({
                                          ...createChatsRecordData(
                                            lastMessageTime:
                                                getCurrentTimestamp,
                                            lastMessageSentBy:
                                                currentUserReference,
                                            lastMessage:
                                                _model.textController.text,
                                          ),
                                          ...mapToFirestore(
                                            {
                                              'last_message_seen_by':
                                                  _model.lastSeenBy,
                                              // A new message brings the conversation
                                              // back for members who archived it.
                                              'activeUsers':
                                                  widget.chatRef?.users,
                                            },
                                          ),
                                        });
                                        // clearUsers
                                        _model.lastSeenBy = [];
                                        safeSetState(() {
                                          _model.textController?.clear();
                                        });
                                        _model.imagesUploaded = [];
                                        safeSetState(() {});
                                        if (shouldSetState) {
                                          safeSetState(() {});
                                        }
                                      },
                                      autofocus: true,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      textInputAction: TextInputAction.send,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        labelStyle: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .override(
                                              fontFamily: 'Poppins',
                                              letterSpacing: 0.0,
                                            ),
                                        hintText: 'Escreve aqui...',
                                        hintStyle: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .override(
                                              fontFamily: 'Poppins',
                                              letterSpacing: 0.0,
                                            ),
                                        errorStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              fontFamily: 'Poppins',
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .error,
                                              fontSize: 12.0,
                                              letterSpacing: 0.0,
                                            ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: FlutterFlowTheme.of(context)
                                                .alternate,
                                            width: 1.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(24.0),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            width: 1.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(24.0),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: FlutterFlowTheme.of(context)
                                                .error,
                                            width: 1.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(24.0),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: FlutterFlowTheme.of(context)
                                                .error,
                                            width: 1.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(24.0),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFF8DC6BF),
                                        contentPadding:
                                            EdgeInsetsDirectional.fromSTEB(
                                                16.0, 16.0, 56.0, 16.0),
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Poppins',
                                            letterSpacing: 0.0,
                                          ),
                                      maxLines: 12,
                                      minLines: 1,
                                      cursorColor:
                                          FlutterFlowTheme.of(context).primary,
                                      validator: _model.textControllerValidator
                                          .asValidator(context),
                                      inputFormatters: [
                                        if (!isAndroid && !isiOS)
                                          TextInputFormatter.withFunction(
                                              (oldValue, newValue) {
                                            return TextEditingValue(
                                              selection: newValue.selection,
                                              text: newValue.text
                                                  .toCapitalization(
                                                      TextCapitalization
                                                          .sentences),
                                            );
                                          }),
                                      ],
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: AlignmentDirectional(1.0, 0.0),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 4.0, 6.0, 4.0),
                                    child: FlutterFlowIconButton(
                                      borderRadius: 20.0,
                                      borderWidth: 1.0,
                                      buttonSize: 40.0,
                                      fillColor:
                                          FlutterFlowTheme.of(context).tertiary,
                                      icon: Icon(
                                        Icons.send_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                        size: 20.0,
                                      ),
                                      onPressed: () async {
                                        var shouldSetState = false;
                                        if (_model.formKey.currentState ==
                                                null ||
                                            !_model.formKey.currentState!
                                                .validate()) {
                                          return;
                                        }
                                        if (widget.chatRef!.users.length <=
                                            1) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Não há mais nenhum utilizador na conversa.',
                                                style: TextStyle(
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryBackground,
                                                ),
                                              ),
                                              duration:
                                                  Duration(milliseconds: 4000),
                                              backgroundColor: Colors.black,
                                            ),
                                          );
                                          if (shouldSetState) {
                                            safeSetState(() {});
                                          }
                                          return;
                                        }
                                        // newChatMessage

                                        var chatMessagesRecordReference =
                                            ChatMessagesRecord.collection.doc();
                                        await chatMessagesRecordReference
                                            .set(createChatMessagesRecordData(
                                          user: currentUserReference,
                                          chat: widget.chatRef?.reference,
                                          text: _model.textController.text,
                                          timestamp: getCurrentTimestamp,
                                          image: () {
                                            if (_model.uploadedFile?.photo !=
                                                    null &&
                                                _model.uploadedFile?.photo !=
                                                    '') {
                                              return _model.uploadedFile?.photo;
                                            } else if (_model
                                                        .uploadedFile?.file !=
                                                    null &&
                                                _model.uploadedFile?.file !=
                                                    '') {
                                              return _model
                                                  .imagesUploaded.firstOrNull;
                                            } else {
                                              return null;
                                            }
                                          }(),
                                          isNotification: false,
                                          video: _model.uploadedFile?.video,
                                          file: _model.uploadedFile?.file,
                                          proposal: updateProposalStruct(
                                            _model.uploadedFile?.proposal,
                                            clearUnsetFields: false,
                                            create: true,
                                          ),
                                        ));
                                        _model.newChatMessage2 =
                                            ChatMessagesRecord
                                                .getDocumentFromData(
                                                    createChatMessagesRecordData(
                                                      user:
                                                          currentUserReference,
                                                      chat: widget
                                                          .chatRef?.reference,
                                                      text: _model
                                                          .textController.text,
                                                      timestamp:
                                                          getCurrentTimestamp,
                                                      image: () {
                                                        if (_model.uploadedFile
                                                                    ?.photo !=
                                                                null &&
                                                            _model.uploadedFile
                                                                    ?.photo !=
                                                                '') {
                                                          return _model
                                                              .uploadedFile
                                                              ?.photo;
                                                        } else if (_model
                                                                    .uploadedFile
                                                                    ?.file !=
                                                                null &&
                                                            _model.uploadedFile
                                                                    ?.file !=
                                                                '') {
                                                          return _model
                                                              .imagesUploaded
                                                              .firstOrNull;
                                                        } else {
                                                          return null;
                                                        }
                                                      }(),
                                                      isNotification: false,
                                                      video: _model
                                                          .uploadedFile?.video,
                                                      file: _model
                                                          .uploadedFile?.file,
                                                      proposal:
                                                          updateProposalStruct(
                                                        _model.uploadedFile
                                                            ?.proposal,
                                                        clearUnsetFields: false,
                                                        create: true,
                                                      ),
                                                    ),
                                                    chatMessagesRecordReference);
                                        shouldSetState = true;
                                        // clearUsers
                                        _model.lastSeenBy = [];
                                        // In order to add a single user reference to a list of user references we are adding our current user reference to a page state.
                                        //
                                        // We will then set the value of the user reference list from this page state.
                                        // addMyUserToList
                                        _model.addToLastSeenBy(
                                            currentUserReference!);
                                        // updateChatDocument

                                        await widget.chatRef!.reference
                                            .update({
                                          ...createChatsRecordData(
                                            lastMessageTime:
                                                getCurrentTimestamp,
                                            lastMessageSentBy:
                                                currentUserReference,
                                            lastMessage:
                                                _model.textController.text,
                                          ),
                                          ...mapToFirestore(
                                            {
                                              'last_message_seen_by':
                                                  _model.lastSeenBy,
                                              // A new message brings the conversation
                                              // back for members who archived it.
                                              'activeUsers':
                                                  widget.chatRef?.users,
                                            },
                                          ),
                                        });
                                        // clearUsers
                                        _model.lastSeenBy = [];
                                        safeSetState(() {
                                          _model.textController?.clear();
                                        });
                                        _model.imagesUploaded = [];
                                        safeSetState(() {});
                                        if (shouldSetState) {
                                          safeSetState(() {});
                                        }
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
