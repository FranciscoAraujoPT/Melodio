// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ChatUploadedFileStruct extends FFFirebaseStruct {
  ChatUploadedFileStruct({
    String? file,
    String? photo,
    String? video,
    String? audio,
    ProposalStruct? proposal,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _file = file,
        _photo = photo,
        _video = video,
        _audio = audio,
        _proposal = proposal,
        super(firestoreUtilData);

  // "file" field.
  String? _file;
  String get file => _file ?? '';
  set file(String? val) => _file = val;

  bool hasFile() => _file != null;

  // "photo" field.
  String? _photo;
  String get photo => _photo ?? '';
  set photo(String? val) => _photo = val;

  bool hasPhoto() => _photo != null;

  // "video" field.
  String? _video;
  String get video => _video ?? '';
  set video(String? val) => _video = val;

  bool hasVideo() => _video != null;

  // "audio" field.
  String? _audio;
  String get audio => _audio ?? '';
  set audio(String? val) => _audio = val;

  bool hasAudio() => _audio != null;

  // "proposal" field.
  ProposalStruct? _proposal;
  ProposalStruct get proposal => _proposal ?? ProposalStruct();
  set proposal(ProposalStruct? val) => _proposal = val;

  void updateProposal(Function(ProposalStruct) updateFn) {
    updateFn(_proposal ??= ProposalStruct());
  }

  bool hasProposal() => _proposal != null;

  static ChatUploadedFileStruct fromMap(Map<String, dynamic> data) =>
      ChatUploadedFileStruct(
        file: data['file'] as String?,
        photo: data['photo'] as String?,
        video: data['video'] as String?,
        audio: data['audio'] as String?,
        proposal: data['proposal'] is ProposalStruct
            ? data['proposal']
            : ProposalStruct.maybeFromMap(data['proposal']),
      );

  static ChatUploadedFileStruct? maybeFromMap(dynamic data) => data is Map
      ? ChatUploadedFileStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'file': _file,
        'photo': _photo,
        'video': _video,
        'audio': _audio,
        'proposal': _proposal?.toMap(),
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'file': serializeParam(
          _file,
          ParamType.String,
        ),
        'photo': serializeParam(
          _photo,
          ParamType.String,
        ),
        'video': serializeParam(
          _video,
          ParamType.String,
        ),
        'audio': serializeParam(
          _audio,
          ParamType.String,
        ),
        'proposal': serializeParam(
          _proposal,
          ParamType.DataStruct,
        ),
      }.withoutNulls;

  static ChatUploadedFileStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      ChatUploadedFileStruct(
        file: deserializeParam(
          data['file'],
          ParamType.String,
          false,
        ),
        photo: deserializeParam(
          data['photo'],
          ParamType.String,
          false,
        ),
        video: deserializeParam(
          data['video'],
          ParamType.String,
          false,
        ),
        audio: deserializeParam(
          data['audio'],
          ParamType.String,
          false,
        ),
        proposal: deserializeStructParam(
          data['proposal'],
          ParamType.DataStruct,
          false,
          structBuilder: ProposalStruct.fromSerializableMap,
        ),
      );

  @override
  String toString() => 'ChatUploadedFileStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ChatUploadedFileStruct &&
        file == other.file &&
        photo == other.photo &&
        video == other.video &&
        audio == other.audio &&
        proposal == other.proposal;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([file, photo, video, audio, proposal]);
}

ChatUploadedFileStruct createChatUploadedFileStruct({
  String? file,
  String? photo,
  String? video,
  String? audio,
  ProposalStruct? proposal,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    ChatUploadedFileStruct(
      file: file,
      photo: photo,
      video: video,
      audio: audio,
      proposal: proposal ?? (clearUnsetFields ? ProposalStruct() : null),
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

ChatUploadedFileStruct? updateChatUploadedFileStruct(
  ChatUploadedFileStruct? chatUploadedFile, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    chatUploadedFile
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addChatUploadedFileStructData(
  Map<String, dynamic> firestoreData,
  ChatUploadedFileStruct? chatUploadedFile,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (chatUploadedFile == null) {
    return;
  }
  if (chatUploadedFile.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && chatUploadedFile.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final chatUploadedFileData =
      getChatUploadedFileFirestoreData(chatUploadedFile, forFieldValue);
  final nestedData =
      chatUploadedFileData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = chatUploadedFile.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getChatUploadedFileFirestoreData(
  ChatUploadedFileStruct? chatUploadedFile, [
  bool forFieldValue = false,
]) {
  if (chatUploadedFile == null) {
    return {};
  }
  final firestoreData = mapToFirestore(chatUploadedFile.toMap());

  // Handle nested data for "proposal" field.
  addProposalStructData(
    firestoreData,
    chatUploadedFile.hasProposal() ? chatUploadedFile.proposal : null,
    'proposal',
    forFieldValue,
  );

  // Add any Firestore field values
  mapToFirestore(chatUploadedFile.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getChatUploadedFileListFirestoreData(
  List<ChatUploadedFileStruct>? chatUploadedFiles,
) =>
    chatUploadedFiles
        ?.map((e) => getChatUploadedFileFirestoreData(e, true))
        .toList() ??
    [];
