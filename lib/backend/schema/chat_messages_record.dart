import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ChatMessagesRecord extends FirestoreRecord {
  ChatMessagesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "chat" field.
  DocumentReference? _chat;
  DocumentReference? get chat => _chat;
  bool hasChat() => _chat != null;

  // "text" field.
  String? _text;
  String get text => _text ?? '';
  bool hasText() => _text != null;

  // "timestamp" field.
  DateTime? _timestamp;
  DateTime? get timestamp => _timestamp;
  bool hasTimestamp() => _timestamp != null;

  // "image" field.
  String? _image;
  String get image => _image ?? '';
  bool hasImage() => _image != null;

  // "video" field.
  String? _video;
  String get video => _video ?? '';
  bool hasVideo() => _video != null;

  // "user" field.
  DocumentReference? _user;
  DocumentReference? get user => _user;
  bool hasUser() => _user != null;

  // "isNotification" field.
  bool? _isNotification;
  bool get isNotification => _isNotification ?? false;
  bool hasIsNotification() => _isNotification != null;

  // "file" field.
  String? _file;
  String get file => _file ?? '';
  bool hasFile() => _file != null;

  // "proposal" field.
  ProposalStruct? _proposal;
  ProposalStruct get proposal => _proposal ?? ProposalStruct();
  bool hasProposal() => _proposal != null;

  void _initializeFields() {
    _chat = snapshotData['chat'] as DocumentReference?;
    _text = snapshotData['text'] as String?;
    _timestamp = snapshotData['timestamp'] as DateTime?;
    _image = snapshotData['image'] as String?;
    _video = snapshotData['video'] as String?;
    _user = snapshotData['user'] as DocumentReference?;
    _isNotification = snapshotData['isNotification'] as bool?;
    _file = snapshotData['file'] as String?;
    _proposal = snapshotData['proposal'] is ProposalStruct
        ? snapshotData['proposal']
        : ProposalStruct.maybeFromMap(snapshotData['proposal']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('chat_messages');

  static Stream<ChatMessagesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ChatMessagesRecord.fromSnapshot(s));

  static Future<ChatMessagesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ChatMessagesRecord.fromSnapshot(s));

  static ChatMessagesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ChatMessagesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ChatMessagesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ChatMessagesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ChatMessagesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ChatMessagesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createChatMessagesRecordData({
  DocumentReference? chat,
  String? text,
  DateTime? timestamp,
  String? image,
  String? video,
  DocumentReference? user,
  bool? isNotification,
  String? file,
  ProposalStruct? proposal,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'chat': chat,
      'text': text,
      'timestamp': timestamp,
      'image': image,
      'video': video,
      'user': user,
      'isNotification': isNotification,
      'file': file,
      'proposal': ProposalStruct().toMap(),
    }.withoutNulls,
  );

  // Handle nested data for "proposal" field.
  addProposalStructData(firestoreData, proposal, 'proposal');

  return firestoreData;
}

class ChatMessagesRecordDocumentEquality
    implements Equality<ChatMessagesRecord> {
  const ChatMessagesRecordDocumentEquality();

  @override
  bool equals(ChatMessagesRecord? e1, ChatMessagesRecord? e2) {
    return e1?.chat == e2?.chat &&
        e1?.text == e2?.text &&
        e1?.timestamp == e2?.timestamp &&
        e1?.image == e2?.image &&
        e1?.video == e2?.video &&
        e1?.user == e2?.user &&
        e1?.isNotification == e2?.isNotification &&
        e1?.file == e2?.file &&
        e1?.proposal == e2?.proposal;
  }

  @override
  int hash(ChatMessagesRecord? e) => const ListEquality().hash([
        e?.chat,
        e?.text,
        e?.timestamp,
        e?.image,
        e?.video,
        e?.user,
        e?.isNotification,
        e?.file,
        e?.proposal
      ]);

  @override
  bool isValidKey(Object? o) => o is ChatMessagesRecord;
}
