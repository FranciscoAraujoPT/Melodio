import '/backend/backend.dart';
import '/components/profile/user_profile_ads/user_profile_ads_widget.dart';
import '/components/profile/user_profile_description/user_profile_description_widget.dart';
import '/components/profile/user_profile_posts/user_profile_posts_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'dart:async';
import 'profile_widget.dart' show ProfileWidget;
import 'package:flutter/material.dart';

class ProfileModel extends FlutterFlowModel<ProfileWidget> {
  ///  Local state fields for this page.

  bool newPostFlag = false;

  bool newPostFlagOpacity = false;

  bool createPostFlag = false;

  bool isFirstPost = false;

  bool editPostFlag = false;

  bool editPostFlagOpacity = false;

  int? editPostIndex;

  bool isAds = false;

  bool editProfileFlag = false;

  List<MusicStylesRecord> musicStylesList = [];
  void addToMusicStylesList(MusicStylesRecord item) =>
      musicStylesList.add(item);
  void removeFromMusicStylesList(MusicStylesRecord item) =>
      musicStylesList.remove(item);
  void removeAtIndexFromMusicStylesList(int index) =>
      musicStylesList.removeAt(index);
  void insertAtIndexInMusicStylesList(int index, MusicStylesRecord item) =>
      musicStylesList.insert(index, item);
  void updateMusicStylesListAtIndex(
          int index, Function(MusicStylesRecord) updateFn) =>
      musicStylesList[index] = updateFn(musicStylesList[index]);

  List<InstrumentsRecord> instrumentsList = [];
  void addToInstrumentsList(InstrumentsRecord item) =>
      instrumentsList.add(item);
  void removeFromInstrumentsList(InstrumentsRecord item) =>
      instrumentsList.remove(item);
  void removeAtIndexFromInstrumentsList(int index) =>
      instrumentsList.removeAt(index);
  void insertAtIndexInInstrumentsList(int index, InstrumentsRecord item) =>
      instrumentsList.insert(index, item);
  void updateInstrumentsListAtIndex(
          int index, Function(InstrumentsRecord) updateFn) =>
      instrumentsList[index] = updateFn(instrumentsList[index]);

  LocationStruct? userLocation;
  void updateUserLocationStruct(Function(LocationStruct) updateFn) {
    updateFn(userLocation ??= LocationStruct());
  }

  List<String> repertoireList = [];
  void addToRepertoireList(String item) => repertoireList.add(item);
  void removeFromRepertoireList(String item) => repertoireList.remove(item);
  void removeAtIndexFromRepertoireList(int index) =>
      repertoireList.removeAt(index);
  void insertAtIndexInRepertoireList(int index, String item) =>
      repertoireList.insert(index, item);
  void updateRepertoireListAtIndex(int index, Function(String) updateFn) =>
      repertoireList[index] = updateFn(repertoireList[index]);

  bool deletePostFlag = false;

  List<DocumentReference> chatUsersList = [];
  void addToChatUsersList(DocumentReference item) => chatUsersList.add(item);
  void removeFromChatUsersList(DocumentReference item) =>
      chatUsersList.remove(item);
  void removeAtIndexFromChatUsersList(int index) =>
      chatUsersList.removeAt(index);
  void insertAtIndexInChatUsersList(int index, DocumentReference item) =>
      chatUsersList.insert(index, item);
  void updateChatUsersListAtIndex(
          int index, Function(DocumentReference) updateFn) =>
      chatUsersList[index] = updateFn(chatUsersList[index]);

  ///  State fields for stateful widgets in this page.

  Completer<UserRecord>? documentRequestCompleter;
  // Stores action output result for [Firestore Query - Query a collection] action in Button widget.
  ArtistRecord? artistIntrumentsStyles;
  // Stores action output result for [Backend Call - Read Document] action in Button widget.
  MusicStylesRecord? musicStyles;
  // Stores action output result for [Backend Call - Read Document] action in Button widget.
  InstrumentsRecord? instrument;
  // Stores action output result for [Firestore Query - Query a collection] action in Button widget.
  ChatsRecord? chatOption1;
  // Stores action output result for [Firestore Query - Query a collection] action in Button widget.
  ChatsRecord? chatOption2;
  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  ChatsRecord? newChatThread;
  // State field(s) for PageView widget.
  PageController? pageViewController1;

  int get pageViewCurrentIndex1 => pageViewController1 != null &&
          pageViewController1!.hasClients &&
          pageViewController1!.page != null
      ? pageViewController1!.page!.round()
      : 0;
  // Model for user_profile_posts component.
  late UserProfilePostsModel userProfilePostsModel1;
  // Model for user_profile_ads component.
  late UserProfileAdsModel userProfileAdsModel1;
  // Model for user_profile_description component.
  late UserProfileDescriptionModel userProfileDescriptionModel1;
  // State field(s) for PageView widget.
  PageController? pageViewController2;

  int get pageViewCurrentIndex2 => pageViewController2 != null &&
          pageViewController2!.hasClients &&
          pageViewController2!.page != null
      ? pageViewController2!.page!.round()
      : 0;
  // Model for user_profile_ads component.
  late UserProfileAdsModel userProfileAdsModel2;
  // Model for user_profile_description component.
  late UserProfileDescriptionModel userProfileDescriptionModel2;
  // State field(s) for PageView widget.
  PageController? pageViewController3;

  int get pageViewCurrentIndex3 => pageViewController3 != null &&
          pageViewController3!.hasClients &&
          pageViewController3!.page != null
      ? pageViewController3!.page!.round()
      : 0;
  // Model for user_profile_posts component.
  late UserProfilePostsModel userProfilePostsModel2;
  // Model for user_profile_description component.
  late UserProfileDescriptionModel userProfileDescriptionModel3;
  // State field(s) for Description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // State field(s) for PlacePicker widget.
  FFPlace placePickerValue = FFPlace();
  // State field(s) for MusicStyles widget.
  final musicStylesKey = GlobalKey();
  FocusNode? musicStylesFocusNode;
  TextEditingController? musicStylesTextController;
  String? musicStylesSelectedOption;
  String? Function(BuildContext, String?)? musicStylesTextControllerValidator;
  List<MusicStylesRecord> simpleSearchResults1 = [];
  // State field(s) for Instruments widget.
  final instrumentsKey = GlobalKey();
  FocusNode? instrumentsFocusNode;
  TextEditingController? instrumentsTextController;
  String? instrumentsSelectedOption;
  String? Function(BuildContext, String?)? instrumentsTextControllerValidator;
  List<InstrumentsRecord> simpleSearchResults2 = [];
  // State field(s) for Repertoire widget.
  FocusNode? repertoireFocusNode;
  TextEditingController? repertoireTextController;
  String? Function(BuildContext, String?)? repertoireTextControllerValidator;
  // Stores action output result for [Firestore Query - Query a collection] action in Button widget.
  ArtistRecord? artistProfileUpdate;

  @override
  void initState(BuildContext context) {
    userProfilePostsModel1 =
        createModel(context, () => UserProfilePostsModel());
    userProfileAdsModel1 = createModel(context, () => UserProfileAdsModel());
    userProfileDescriptionModel1 =
        createModel(context, () => UserProfileDescriptionModel());
    userProfileAdsModel2 = createModel(context, () => UserProfileAdsModel());
    userProfileDescriptionModel2 =
        createModel(context, () => UserProfileDescriptionModel());
    userProfilePostsModel2 =
        createModel(context, () => UserProfilePostsModel());
    userProfileDescriptionModel3 =
        createModel(context, () => UserProfileDescriptionModel());
  }

  @override
  void dispose() {
    userProfilePostsModel1.dispose();
    userProfileAdsModel1.dispose();
    userProfileDescriptionModel1.dispose();
    userProfileAdsModel2.dispose();
    userProfileDescriptionModel2.dispose();
    userProfilePostsModel2.dispose();
    userProfileDescriptionModel3.dispose();
    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    musicStylesFocusNode?.dispose();

    instrumentsFocusNode?.dispose();

    repertoireFocusNode?.dispose();
    repertoireTextController?.dispose();
  }

  /// Additional helper methods.
  Future waitForDocumentRequestCompleted({
    double minWait = 0,
    double maxWait = double.infinity,
  }) async {
    final stopwatch = Stopwatch()..start();
    while (true) {
      await Future.delayed(Duration(milliseconds: 50));
      final timeElapsed = stopwatch.elapsedMilliseconds;
      final requestComplete = documentRequestCompleter?.isCompleted ?? false;
      if (timeElapsed > maxWait || (requestComplete && timeElapsed > minWait)) {
        break;
      }
    }
  }
}
