// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class MediaPositionStruct extends FFFirebaseStruct {
  MediaPositionStruct({
    double? offsetX,
    double? offsetY,
    double? scale,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _offsetX = offsetX,
        _offsetY = offsetY,
        _scale = scale,
        super(firestoreUtilData);

  // "offsetX" field.
  double? _offsetX;
  double get offsetX => _offsetX ?? 0.0;
  set offsetX(double? val) => _offsetX = val;

  void incrementOffsetX(double amount) => offsetX = offsetX + amount;

  bool hasOffsetX() => _offsetX != null;

  // "offsetY" field.
  double? _offsetY;
  double get offsetY => _offsetY ?? 0.0;
  set offsetY(double? val) => _offsetY = val;

  void incrementOffsetY(double amount) => offsetY = offsetY + amount;

  bool hasOffsetY() => _offsetY != null;

  // "scale" field.
  double? _scale;
  double get scale => _scale ?? 1.0;
  set scale(double? val) => _scale = val;

  void incrementScale(double amount) => scale = scale + amount;

  bool hasScale() => _scale != null;

  static MediaPositionStruct fromMap(Map<String, dynamic> data) =>
      MediaPositionStruct(
        offsetX: castToType<double>(data['offsetX']),
        offsetY: castToType<double>(data['offsetY']),
        scale: castToType<double>(data['scale']),
      );

  static MediaPositionStruct? maybeFromMap(dynamic data) => data is Map
      ? MediaPositionStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'offsetX': _offsetX,
        'offsetY': _offsetY,
        'scale': _scale,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'offsetX': serializeParam(
          _offsetX,
          ParamType.double,
        ),
        'offsetY': serializeParam(
          _offsetY,
          ParamType.double,
        ),
        'scale': serializeParam(
          _scale,
          ParamType.double,
        ),
      }.withoutNulls;

  static MediaPositionStruct fromSerializableMap(Map<String, dynamic> data) =>
      MediaPositionStruct(
        offsetX: deserializeParam(
          data['offsetX'],
          ParamType.double,
          false,
        ),
        offsetY: deserializeParam(
          data['offsetY'],
          ParamType.double,
          false,
        ),
        scale: deserializeParam(
          data['scale'],
          ParamType.double,
          false,
        ),
      );

  @override
  String toString() => 'MediaPositionStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is MediaPositionStruct &&
        offsetX == other.offsetX &&
        offsetY == other.offsetY &&
        scale == other.scale;
  }

  @override
  int get hashCode => const ListEquality().hash([offsetX, offsetY, scale]);
}

MediaPositionStruct createMediaPositionStruct({
  double? offsetX,
  double? offsetY,
  double? scale,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    MediaPositionStruct(
      offsetX: offsetX,
      offsetY: offsetY,
      scale: scale,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

MediaPositionStruct? updateMediaPositionStruct(
  MediaPositionStruct? mediaPosition, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    mediaPosition
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addMediaPositionStructData(
  Map<String, dynamic> firestoreData,
  MediaPositionStruct? mediaPosition,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (mediaPosition == null) {
    return;
  }
  if (mediaPosition.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && mediaPosition.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final mediaPositionData =
      getMediaPositionFirestoreData(mediaPosition, forFieldValue);
  final nestedData =
      mediaPositionData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = mediaPosition.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getMediaPositionFirestoreData(
  MediaPositionStruct? mediaPosition, [
  bool forFieldValue = false,
]) {
  if (mediaPosition == null) {
    return {};
  }
  final firestoreData = mapToFirestore(mediaPosition.toMap());

  // Add any Firestore field values
  mapToFirestore(mediaPosition.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getMediaPositionListFirestoreData(
  List<MediaPositionStruct>? mediaPositions,
) =>
    mediaPositions
        ?.map((e) => getMediaPositionFirestoreData(e, true))
        .toList() ??
    [];
