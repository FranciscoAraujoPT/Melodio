import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ArtistRecord extends FirestoreRecord {
  ArtistRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "instruments" field.
  List<DocumentReference>? _instruments;
  List<DocumentReference> get instruments => _instruments ?? const [];
  bool hasInstruments() => _instruments != null;

  // "musicStyles" field.
  List<DocumentReference>? _musicStyles;
  List<DocumentReference> get musicStyles => _musicStyles ?? const [];
  bool hasMusicStyles() => _musicStyles != null;

  // "posts" field.
  List<DocumentReference>? _posts;
  List<DocumentReference> get posts => _posts ?? const [];
  bool hasPosts() => _posts != null;

  // "repertoire" field.
  List<String>? _repertoire;
  List<String> get repertoire => _repertoire ?? const [];
  bool hasRepertoire() => _repertoire != null;

  // "stripeAccountID" field.
  String? _stripeAccountID;
  String get stripeAccountID => _stripeAccountID ?? '';
  bool hasStripeAccountID() => _stripeAccountID != null;

  // "stripeChargesEnable" field.
  bool? _stripeChargesEnable;
  bool get stripeChargesEnable => _stripeChargesEnable ?? false;
  bool hasStripeChargesEnable() => _stripeChargesEnable != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _instruments = getDataList(snapshotData['instruments']);
    _musicStyles = getDataList(snapshotData['musicStyles']);
    _posts = getDataList(snapshotData['posts']);
    _repertoire = getDataList(snapshotData['repertoire']);
    _stripeAccountID = snapshotData['stripeAccountID'] as String?;
    _stripeChargesEnable = snapshotData['stripeChargesEnable'] as bool?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('Artist')
          : FirebaseFirestore.instance.collectionGroup('Artist');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('Artist').doc(id);

  static Stream<ArtistRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ArtistRecord.fromSnapshot(s));

  static Future<ArtistRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ArtistRecord.fromSnapshot(s));

  static ArtistRecord fromSnapshot(DocumentSnapshot snapshot) => ArtistRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ArtistRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ArtistRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ArtistRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ArtistRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createArtistRecordData({
  String? stripeAccountID,
  bool? stripeChargesEnable,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'stripeAccountID': stripeAccountID,
      'stripeChargesEnable': stripeChargesEnable,
    }.withoutNulls,
  );

  return firestoreData;
}

class ArtistRecordDocumentEquality implements Equality<ArtistRecord> {
  const ArtistRecordDocumentEquality();

  @override
  bool equals(ArtistRecord? e1, ArtistRecord? e2) {
    const listEquality = ListEquality();
    return listEquality.equals(e1?.instruments, e2?.instruments) &&
        listEquality.equals(e1?.musicStyles, e2?.musicStyles) &&
        listEquality.equals(e1?.posts, e2?.posts) &&
        listEquality.equals(e1?.repertoire, e2?.repertoire) &&
        e1?.stripeAccountID == e2?.stripeAccountID &&
        e1?.stripeChargesEnable == e2?.stripeChargesEnable;
  }

  @override
  int hash(ArtistRecord? e) => const ListEquality().hash([
        const ListEquality().hash(e?.instruments),
        const ListEquality().hash(e?.musicStyles),
        const ListEquality().hash(e?.posts),
        const ListEquality().hash(e?.repertoire),
        e?.stripeAccountID,
        e?.stripeChargesEnable
      ]);

  @override
  bool isValidKey(Object? o) => o is ArtistRecord;
}
