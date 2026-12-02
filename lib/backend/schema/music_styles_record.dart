import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class MusicStylesRecord extends FirestoreRecord {
  MusicStylesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  bool hasName() => _name != null;

  // "uid" field.
  String? _uid;
  String get uid => _uid ?? '';
  bool hasUid() => _uid != null;

  void _initializeFields() {
    _name = snapshotData['name'] as String?;
    _uid = snapshotData['uid'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('MusicStyles');

  static Stream<MusicStylesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => MusicStylesRecord.fromSnapshot(s));

  static Future<MusicStylesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => MusicStylesRecord.fromSnapshot(s));

  static MusicStylesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      MusicStylesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static MusicStylesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      MusicStylesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'MusicStylesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is MusicStylesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createMusicStylesRecordData({
  String? name,
  String? uid,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'name': name,
      'uid': uid,
    }.withoutNulls,
  );

  return firestoreData;
}

class MusicStylesRecordDocumentEquality implements Equality<MusicStylesRecord> {
  const MusicStylesRecordDocumentEquality();

  @override
  bool equals(MusicStylesRecord? e1, MusicStylesRecord? e2) {
    return e1?.name == e2?.name && e1?.uid == e2?.uid;
  }

  @override
  int hash(MusicStylesRecord? e) =>
      const ListEquality().hash([e?.name, e?.uid]);

  @override
  bool isValidKey(Object? o) => o is MusicStylesRecord;
}
