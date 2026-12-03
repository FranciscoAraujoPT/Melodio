// ignore_for_file: unnecessary_getters_setters

import '/backend/api/firestore.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ProposalStruct extends FFFirebaseStruct {
  ProposalStruct({
    DocumentReference? ad,
    double? suggestedPrice,
    String? suggestedTitle,
    bool? artistAgree,
    bool? paid,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _ad = ad,
        _suggestedPrice = suggestedPrice,
        _suggestedTitle = suggestedTitle,
        _artistAgree = artistAgree,
        _paid = paid,
        super(firestoreUtilData);

  // "Ad" field.
  DocumentReference? _ad;
  DocumentReference? get ad => _ad;
  set ad(DocumentReference? val) => _ad = val;

  bool hasAd() => _ad != null;

  // "suggested_price" field.
  double? _suggestedPrice;
  double get suggestedPrice => _suggestedPrice ?? 0.0;
  set suggestedPrice(double? val) => _suggestedPrice = val;

  void incrementSuggestedPrice(double amount) =>
      suggestedPrice = suggestedPrice + amount;

  bool hasSuggestedPrice() => _suggestedPrice != null;

  // "suggested_title" field.
  String? _suggestedTitle;
  String get suggestedTitle => _suggestedTitle ?? '';
  set suggestedTitle(String? val) => _suggestedTitle = val;

  bool hasSuggestedTitle() => _suggestedTitle != null;

  // "artist_agree" field.
  bool? _artistAgree;
  bool get artistAgree => _artistAgree ?? false;
  set artistAgree(bool? val) => _artistAgree = val;

  bool hasArtistAgree() => _artistAgree != null;

  // "paid" field: set by the server after a verified payment.
  final bool? _paid;
  bool get paid => _paid ?? false;

  static ProposalStruct fromMap(Map<String, dynamic> data) => ProposalStruct(
        ad: data['Ad'] as DocumentReference?,
        suggestedPrice: castToType<double>(data['suggested_price']),
        suggestedTitle: data['suggested_title'] as String?,
        artistAgree: data['artist_agree'] as bool?,
        paid: data['paid'] as bool?,
      );

  static ProposalStruct? maybeFromMap(dynamic data) =>
      data is Map ? ProposalStruct.fromMap(data.cast<String, dynamic>()) : null;

  Map<String, dynamic> toMap() => {
        'Ad': _ad,
        'suggested_price': _suggestedPrice,
        'suggested_title': _suggestedTitle,
        'artist_agree': _artistAgree,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'Ad': serializeParam(
          _ad,
          ParamType.DocumentReference,
        ),
        'suggested_price': serializeParam(
          _suggestedPrice,
          ParamType.double,
        ),
        'suggested_title': serializeParam(
          _suggestedTitle,
          ParamType.String,
        ),
        'artist_agree': serializeParam(
          _artistAgree,
          ParamType.bool,
        ),
      }.withoutNulls;

  static ProposalStruct fromSerializableMap(Map<String, dynamic> data) =>
      ProposalStruct(
        ad: deserializeParam(
          data['Ad'],
          ParamType.DocumentReference,
          false,
          collectionNamePath: ['Advertisement'],
        ),
        suggestedPrice: deserializeParam(
          data['suggested_price'],
          ParamType.double,
          false,
        ),
        suggestedTitle: deserializeParam(
          data['suggested_title'],
          ParamType.String,
          false,
        ),
        artistAgree: deserializeParam(
          data['artist_agree'],
          ParamType.bool,
          false,
        ),
      );

  @override
  String toString() => 'ProposalStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ProposalStruct &&
        ad == other.ad &&
        suggestedPrice == other.suggestedPrice &&
        suggestedTitle == other.suggestedTitle &&
        artistAgree == other.artistAgree &&
        paid == other.paid;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([ad, suggestedPrice, suggestedTitle, artistAgree, paid]);
}

ProposalStruct createProposalStruct({
  DocumentReference? ad,
  double? suggestedPrice,
  String? suggestedTitle,
  bool? artistAgree,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    ProposalStruct(
      ad: ad,
      suggestedPrice: suggestedPrice,
      suggestedTitle: suggestedTitle,
      artistAgree: artistAgree,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

ProposalStruct? updateProposalStruct(
  ProposalStruct? proposal, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    proposal
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addProposalStructData(
  Map<String, dynamic> firestoreData,
  ProposalStruct? proposal,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (proposal == null) {
    return;
  }
  if (proposal.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && proposal.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final proposalData = getProposalFirestoreData(proposal, forFieldValue);
  final nestedData = proposalData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = proposal.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getProposalFirestoreData(
  ProposalStruct? proposal, [
  bool forFieldValue = false,
]) {
  if (proposal == null) {
    return {};
  }
  final firestoreData = mapToFirestore(proposal.toMap());

  // Add any Firestore field values
  mapToFirestore(proposal.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getProposalListFirestoreData(
  List<ProposalStruct>? proposals,
) =>
    proposals?.map((e) => getProposalFirestoreData(e, true)).toList() ?? [];
