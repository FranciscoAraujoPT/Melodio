import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class PostRecord extends FirestoreRecord {
  PostRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "mediaContent" field.
  MediaStruct? _mediaContent;
  MediaStruct get mediaContent => _mediaContent ?? MediaStruct();
  bool hasMediaContent() => _mediaContent != null;

  // "comments" field.
  List<CommentStruct>? _comments;
  List<CommentStruct> get comments => _comments ?? const [];
  bool hasComments() => _comments != null;

  // "title" field.
  String? _title;
  String get title => _title ?? '';
  bool hasTitle() => _title != null;

  // "songName" field.
  String? _songName;
  String get songName => _songName ?? '';
  bool hasSongName() => _songName != null;

  // "instruments" field.
  List<DocumentReference>? _instruments;
  List<DocumentReference> get instruments => _instruments ?? const [];
  bool hasInstruments() => _instruments != null;

  // "styles" field.
  List<DocumentReference>? _styles;
  List<DocumentReference> get styles => _styles ?? const [];
  bool hasStyles() => _styles != null;

  // "likes" field.
  List<DocumentReference>? _likes;
  List<DocumentReference> get likes => _likes ?? const [];
  bool hasLikes() => _likes != null;

  // "user" field.
  DocumentReference? _user;
  DocumentReference? get user => _user;
  bool hasUser() => _user != null;

  // "uid" field.
  String? _uid;
  String get uid => _uid ?? '';
  bool hasUid() => _uid != null;

  // "createdAt" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "isPremium" field.
  bool? _isPremium;
  bool get isPremium => _isPremium ?? false;
  bool hasIsPremium() => _isPremium != null;

  // "premiumDateEnd" field.
  DateTime? _premiumDateEnd;
  DateTime? get premiumDateEnd => _premiumDateEnd;
  bool hasPremiumDateEnd() => _premiumDateEnd != null;

  void _initializeFields() {
    _mediaContent = snapshotData['mediaContent'] is MediaStruct
        ? snapshotData['mediaContent']
        : MediaStruct.maybeFromMap(snapshotData['mediaContent']);
    _comments = getStructList(
      snapshotData['comments'],
      CommentStruct.fromMap,
    );
    _title = snapshotData['title'] as String?;
    _songName = snapshotData['songName'] as String?;
    _instruments = getDataList(snapshotData['instruments']);
    _styles = getDataList(snapshotData['styles']);
    _likes = getDataList(snapshotData['likes']);
    _user = snapshotData['user'] as DocumentReference?;
    _uid = snapshotData['uid'] as String?;
    _createdAt = snapshotData['createdAt'] as DateTime?;
    _isPremium = snapshotData['isPremium'] as bool?;
    _premiumDateEnd = snapshotData['premiumDateEnd'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('Post');

  static Stream<PostRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => PostRecord.fromSnapshot(s));

  static Future<PostRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => PostRecord.fromSnapshot(s));

  static PostRecord fromSnapshot(DocumentSnapshot snapshot) => PostRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static PostRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      PostRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'PostRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is PostRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createPostRecordData({
  MediaStruct? mediaContent,
  String? title,
  String? songName,
  DocumentReference? user,
  String? uid,
  DateTime? createdAt,
  bool? isPremium,
  DateTime? premiumDateEnd,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'mediaContent': MediaStruct().toMap(),
      'title': title,
      'songName': songName,
      'user': user,
      'uid': uid,
      'createdAt': createdAt,
      'isPremium': isPremium,
      'premiumDateEnd': premiumDateEnd,
    }.withoutNulls,
  );

  // Handle nested data for "mediaContent" field.
  addMediaStructData(firestoreData, mediaContent, 'mediaContent');

  return firestoreData;
}

class PostRecordDocumentEquality implements Equality<PostRecord> {
  const PostRecordDocumentEquality();

  @override
  bool equals(PostRecord? e1, PostRecord? e2) {
    const listEquality = ListEquality();
    return e1?.mediaContent == e2?.mediaContent &&
        listEquality.equals(e1?.comments, e2?.comments) &&
        e1?.title == e2?.title &&
        e1?.songName == e2?.songName &&
        listEquality.equals(e1?.instruments, e2?.instruments) &&
        listEquality.equals(e1?.styles, e2?.styles) &&
        listEquality.equals(e1?.likes, e2?.likes) &&
        e1?.user == e2?.user &&
        e1?.uid == e2?.uid &&
        e1?.createdAt == e2?.createdAt &&
        e1?.isPremium == e2?.isPremium &&
        e1?.premiumDateEnd == e2?.premiumDateEnd;
  }

  @override
  int hash(PostRecord? e) => const ListEquality().hash([
        e?.mediaContent,
        const ListEquality().hash(e?.comments),
        e?.title,
        e?.songName,
        const ListEquality().hash(e?.instruments),
        const ListEquality().hash(e?.styles),
        const ListEquality().hash(e?.likes),
        e?.user,
        e?.uid,
        e?.createdAt,
        e?.isPremium,
        e?.premiumDateEnd
      ]);

  @override
  bool isValidKey(Object? o) => o is PostRecord;
}
