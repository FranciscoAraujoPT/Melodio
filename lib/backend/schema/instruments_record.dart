import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class InstrumentsRecord extends FirestoreRecord {
  InstrumentsRecord._(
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
      FirebaseFirestore.instance.collection('Instruments');

  static Stream<InstrumentsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => InstrumentsRecord.fromSnapshot(s));

  static Future<InstrumentsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => InstrumentsRecord.fromSnapshot(s));

  static InstrumentsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      InstrumentsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static InstrumentsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      InstrumentsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'InstrumentsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is InstrumentsRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createInstrumentsRecordData({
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

class InstrumentsRecordDocumentEquality implements Equality<InstrumentsRecord> {
  const InstrumentsRecordDocumentEquality();

  @override
  bool equals(InstrumentsRecord? e1, InstrumentsRecord? e2) {
    return e1?.name == e2?.name && e1?.uid == e2?.uid;
  }

  @override
  int hash(InstrumentsRecord? e) =>
      const ListEquality().hash([e?.name, e?.uid]);

  @override
  bool isValidKey(Object? o) => o is InstrumentsRecord;
}
