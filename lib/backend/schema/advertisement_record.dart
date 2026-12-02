import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class AdvertisementRecord extends FirestoreRecord {
  AdvertisementRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "title" field.
  String? _title;
  String get title => _title ?? '';
  bool hasTitle() => _title != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  // "location" field.
  LocationStruct? _location;
  LocationStruct get location => _location ?? LocationStruct();
  bool hasLocation() => _location != null;

  // "dateInitial" field.
  DateTime? _dateInitial;
  DateTime? get dateInitial => _dateInitial;
  bool hasDateInitial() => _dateInitial != null;

  // "dateFinal" field.
  DateTime? _dateFinal;
  DateTime? get dateFinal => _dateFinal;
  bool hasDateFinal() => _dateFinal != null;

  // "price" field.
  double? _price;
  double get price => _price ?? 0.0;
  bool hasPrice() => _price != null;

  // "user" field.
  DocumentReference? _user;
  DocumentReference? get user => _user;
  bool hasUser() => _user != null;

  // "uid" field.
  String? _uid;
  String get uid => _uid ?? '';
  bool hasUid() => _uid != null;

  // "isPremium" field.
  bool? _isPremium;
  bool get isPremium => _isPremium ?? false;
  bool hasIsPremium() => _isPremium != null;

  // "premiumDateEnd" field.
  DateTime? _premiumDateEnd;
  DateTime? get premiumDateEnd => _premiumDateEnd;
  bool hasPremiumDateEnd() => _premiumDateEnd != null;

  void _initializeFields() {
    _title = snapshotData['title'] as String?;
    _description = snapshotData['description'] as String?;
    _location = snapshotData['location'] is LocationStruct
        ? snapshotData['location']
        : LocationStruct.maybeFromMap(snapshotData['location']);
    _dateInitial = snapshotData['dateInitial'] as DateTime?;
    _dateFinal = snapshotData['dateFinal'] as DateTime?;
    _price = castToType<double>(snapshotData['price']);
    _user = snapshotData['user'] as DocumentReference?;
    _uid = snapshotData['uid'] as String?;
    _isPremium = snapshotData['isPremium'] as bool?;
    _premiumDateEnd = snapshotData['premiumDateEnd'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('Advertisement');

  static Stream<AdvertisementRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => AdvertisementRecord.fromSnapshot(s));

  static Future<AdvertisementRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => AdvertisementRecord.fromSnapshot(s));

  static AdvertisementRecord fromSnapshot(DocumentSnapshot snapshot) =>
      AdvertisementRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static AdvertisementRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      AdvertisementRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'AdvertisementRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is AdvertisementRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createAdvertisementRecordData({
  String? title,
  String? description,
  LocationStruct? location,
  DateTime? dateInitial,
  DateTime? dateFinal,
  double? price,
  DocumentReference? user,
  String? uid,
  bool? isPremium,
  DateTime? premiumDateEnd,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'title': title,
      'description': description,
      'location': LocationStruct().toMap(),
      'dateInitial': dateInitial,
      'dateFinal': dateFinal,
      'price': price,
      'user': user,
      'uid': uid,
      'isPremium': isPremium,
      'premiumDateEnd': premiumDateEnd,
    }.withoutNulls,
  );

  // Handle nested data for "location" field.
  addLocationStructData(firestoreData, location, 'location');

  return firestoreData;
}

class AdvertisementRecordDocumentEquality
    implements Equality<AdvertisementRecord> {
  const AdvertisementRecordDocumentEquality();

  @override
  bool equals(AdvertisementRecord? e1, AdvertisementRecord? e2) {
    return e1?.title == e2?.title &&
        e1?.description == e2?.description &&
        e1?.location == e2?.location &&
        e1?.dateInitial == e2?.dateInitial &&
        e1?.dateFinal == e2?.dateFinal &&
        e1?.price == e2?.price &&
        e1?.user == e2?.user &&
        e1?.uid == e2?.uid &&
        e1?.isPremium == e2?.isPremium &&
        e1?.premiumDateEnd == e2?.premiumDateEnd;
  }

  @override
  int hash(AdvertisementRecord? e) => const ListEquality().hash([
        e?.title,
        e?.description,
        e?.location,
        e?.dateInitial,
        e?.dateFinal,
        e?.price,
        e?.user,
        e?.uid,
        e?.isPremium,
        e?.premiumDateEnd
      ]);

  @override
  bool isValidKey(Object? o) => o is AdvertisementRecord;
}
