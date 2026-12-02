import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class BuyerRecord extends FirestoreRecord {
  BuyerRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "advertisements" field.
  List<DocumentReference>? _advertisements;
  List<DocumentReference> get advertisements => _advertisements ?? const [];
  bool hasAdvertisements() => _advertisements != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _advertisements = getDataList(snapshotData['advertisements']);
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('Buyer')
          : FirebaseFirestore.instance.collectionGroup('Buyer');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('Buyer').doc(id);

  static Stream<BuyerRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => BuyerRecord.fromSnapshot(s));

  static Future<BuyerRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => BuyerRecord.fromSnapshot(s));

  static BuyerRecord fromSnapshot(DocumentSnapshot snapshot) => BuyerRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static BuyerRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      BuyerRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'BuyerRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is BuyerRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createBuyerRecordData() {
  final firestoreData = mapToFirestore(
    <String, dynamic>{}.withoutNulls,
  );

  return firestoreData;
}

class BuyerRecordDocumentEquality implements Equality<BuyerRecord> {
  const BuyerRecordDocumentEquality();

  @override
  bool equals(BuyerRecord? e1, BuyerRecord? e2) {
    const listEquality = ListEquality();
    return listEquality.equals(e1?.advertisements, e2?.advertisements);
  }

  @override
  int hash(BuyerRecord? e) =>
      const ListEquality().hash([const ListEquality().hash(e?.advertisements)]);

  @override
  bool isValidKey(Object? o) => o is BuyerRecord;
}
