// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class FeedFiltersStruct extends FFFirebaseStruct {
  FeedFiltersStruct({
    List<DocumentReference>? instruments,
    List<DocumentReference>? styles,
    LatLng? location,
    double? radiusKm,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _instruments = instruments,
        _styles = styles,
        _location = location,
        _radiusKm = radiusKm,
        super(firestoreUtilData);

  // "instruments" field.
  List<DocumentReference>? _instruments;
  List<DocumentReference> get instruments => _instruments ?? const [];
  set instruments(List<DocumentReference>? val) => _instruments = val;

  void updateInstruments(Function(List<DocumentReference>) updateFn) {
    updateFn(_instruments ??= []);
  }

  bool hasInstruments() => _instruments != null;

  // "styles" field.
  List<DocumentReference>? _styles;
  List<DocumentReference> get styles => _styles ?? const [];
  set styles(List<DocumentReference>? val) => _styles = val;

  void updateStyles(Function(List<DocumentReference>) updateFn) {
    updateFn(_styles ??= []);
  }

  bool hasStyles() => _styles != null;

  // "location" field.
  LatLng? _location;
  LatLng? get location => _location;
  set location(LatLng? val) => _location = val;

  bool hasLocation() => _location != null;

  // "radiusKm" field.
  double? _radiusKm;
  double get radiusKm => _radiusKm ?? 0.0;
  set radiusKm(double? val) => _radiusKm = val;

  void incrementRadiusKm(double amount) => radiusKm = radiusKm + amount;

  bool hasRadiusKm() => _radiusKm != null;

  static FeedFiltersStruct fromMap(Map<String, dynamic> data) =>
      FeedFiltersStruct(
        instruments: getDataList(data['instruments']),
        styles: getDataList(data['styles']),
        location: data['location'] as LatLng?,
        radiusKm: castToType<double>(data['radiusKm']),
      );

  static FeedFiltersStruct? maybeFromMap(dynamic data) => data is Map
      ? FeedFiltersStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'instruments': _instruments,
        'styles': _styles,
        'location': _location,
        'radiusKm': _radiusKm,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'instruments': serializeParam(
          _instruments,
          ParamType.DocumentReference,
          isList: true,
        ),
        'styles': serializeParam(
          _styles,
          ParamType.DocumentReference,
          isList: true,
        ),
        'location': serializeParam(
          _location,
          ParamType.LatLng,
        ),
        'radiusKm': serializeParam(
          _radiusKm,
          ParamType.double,
        ),
      }.withoutNulls;

  static FeedFiltersStruct fromSerializableMap(Map<String, dynamic> data) =>
      FeedFiltersStruct(
        instruments: deserializeParam<DocumentReference>(
          data['instruments'],
          ParamType.DocumentReference,
          true,
          collectionNamePath: ['Instruments'],
        ),
        styles: deserializeParam<DocumentReference>(
          data['styles'],
          ParamType.DocumentReference,
          true,
          collectionNamePath: ['MusicStyles'],
        ),
        location: deserializeParam(
          data['location'],
          ParamType.LatLng,
          false,
        ),
        radiusKm: deserializeParam(
          data['radiusKm'],
          ParamType.double,
          false,
        ),
      );

  @override
  String toString() => 'FeedFiltersStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    const listEquality = ListEquality();
    return other is FeedFiltersStruct &&
        listEquality.equals(instruments, other.instruments) &&
        listEquality.equals(styles, other.styles) &&
        location == other.location &&
        radiusKm == other.radiusKm;
  }

  @override
  int get hashCode => const ListEquality().hash([
        const ListEquality().hash(instruments),
        const ListEquality().hash(styles),
        location,
        radiusKm
      ]);
}

FeedFiltersStruct createFeedFiltersStruct({
  LatLng? location,
  double? radiusKm,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    FeedFiltersStruct(
      location: location,
      radiusKm: radiusKm,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

FeedFiltersStruct? updateFeedFiltersStruct(
  FeedFiltersStruct? feedFilters, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    feedFilters
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addFeedFiltersStructData(
  Map<String, dynamic> firestoreData,
  FeedFiltersStruct? feedFilters,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (feedFilters == null) {
    return;
  }
  if (feedFilters.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && feedFilters.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final feedFiltersData =
      getFeedFiltersFirestoreData(feedFilters, forFieldValue);
  final nestedData =
      feedFiltersData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = feedFilters.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getFeedFiltersFirestoreData(
  FeedFiltersStruct? feedFilters, [
  bool forFieldValue = false,
]) {
  if (feedFilters == null) {
    return {};
  }
  final firestoreData = mapToFirestore(feedFilters.toMap());

  // Add any Firestore field values
  mapToFirestore(feedFilters.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getFeedFiltersListFirestoreData(
  List<FeedFiltersStruct>? feedFilterss,
) =>
    feedFilterss?.map((e) => getFeedFiltersFirestoreData(e, true)).toList() ??
    [];
