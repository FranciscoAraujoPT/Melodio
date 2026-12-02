// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class MediaFilePickerStruct extends FFFirebaseStruct {
  MediaFilePickerStruct({
    String? filename,
    List<int>? bytesList,
    int? duration,
    MediaType? type,
    MediaPositionStruct? position,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _filename = filename,
        _bytesList = bytesList,
        _duration = duration,
        _type = type,
        _position = position,
        super(firestoreUtilData);

  // "filename" field.
  String? _filename;
  String get filename => _filename ?? '';
  set filename(String? val) => _filename = val;

  bool hasFilename() => _filename != null;

  // "bytesList" field.
  List<int>? _bytesList;
  List<int> get bytesList => _bytesList ?? const [];
  set bytesList(List<int>? val) => _bytesList = val;

  void updateBytesList(Function(List<int>) updateFn) {
    updateFn(_bytesList ??= []);
  }

  bool hasBytesList() => _bytesList != null;

  // "duration" field.
  int? _duration;
  int get duration => _duration ?? 0;
  set duration(int? val) => _duration = val;

  void incrementDuration(int amount) => duration = duration + amount;

  bool hasDuration() => _duration != null;

  // "type" field.
  MediaType? _type;
  MediaType? get type => _type;
  set type(MediaType? val) => _type = val;

  bool hasType() => _type != null;

  // "position" field.
  MediaPositionStruct? _position;
  MediaPositionStruct get position => _position ?? MediaPositionStruct();
  set position(MediaPositionStruct? val) => _position = val;

  void updatePosition(Function(MediaPositionStruct) updateFn) {
    updateFn(_position ??= MediaPositionStruct());
  }

  bool hasPosition() => _position != null;

  static MediaFilePickerStruct fromMap(Map<String, dynamic> data) =>
      MediaFilePickerStruct(
        filename: data['filename'] as String?,
        bytesList: getDataList(data['bytesList']),
        duration: castToType<int>(data['duration']),
        type: data['type'] is MediaType
            ? data['type']
            : deserializeEnum<MediaType>(data['type']),
        position: data['position'] is MediaPositionStruct
            ? data['position']
            : MediaPositionStruct.maybeFromMap(data['position']),
      );

  static MediaFilePickerStruct? maybeFromMap(dynamic data) => data is Map
      ? MediaFilePickerStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'filename': _filename,
        'bytesList': _bytesList,
        'duration': _duration,
        'type': _type?.serialize(),
        'position': _position?.toMap(),
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'filename': serializeParam(
          _filename,
          ParamType.String,
        ),
        'bytesList': serializeParam(
          _bytesList,
          ParamType.int,
          isList: true,
        ),
        'duration': serializeParam(
          _duration,
          ParamType.int,
        ),
        'type': serializeParam(
          _type,
          ParamType.Enum,
        ),
        'position': serializeParam(
          _position,
          ParamType.DataStruct,
        ),
      }.withoutNulls;

  static MediaFilePickerStruct fromSerializableMap(Map<String, dynamic> data) =>
      MediaFilePickerStruct(
        filename: deserializeParam(
          data['filename'],
          ParamType.String,
          false,
        ),
        bytesList: deserializeParam<int>(
          data['bytesList'],
          ParamType.int,
          true,
        ),
        duration: deserializeParam(
          data['duration'],
          ParamType.int,
          false,
        ),
        type: deserializeParam<MediaType>(
          data['type'],
          ParamType.Enum,
          false,
        ),
        position: deserializeStructParam(
          data['position'],
          ParamType.DataStruct,
          false,
          structBuilder: MediaPositionStruct.fromSerializableMap,
        ),
      );

  @override
  String toString() => 'MediaFilePickerStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    const listEquality = ListEquality();
    return other is MediaFilePickerStruct &&
        filename == other.filename &&
        listEquality.equals(bytesList, other.bytesList) &&
        duration == other.duration &&
        type == other.type &&
        position == other.position;
  }

  @override
  int get hashCode => const ListEquality().hash([
        filename,
        const ListEquality().hash(bytesList),
        duration,
        type,
        position
      ]);
}

MediaFilePickerStruct createMediaFilePickerStruct({
  String? filename,
  int? duration,
  MediaType? type,
  MediaPositionStruct? position,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    MediaFilePickerStruct(
      filename: filename,
      duration: duration,
      type: type,
      position: position ?? (clearUnsetFields ? MediaPositionStruct() : null),
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

MediaFilePickerStruct? updateMediaFilePickerStruct(
  MediaFilePickerStruct? mediaFilePicker, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    mediaFilePicker
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addMediaFilePickerStructData(
  Map<String, dynamic> firestoreData,
  MediaFilePickerStruct? mediaFilePicker,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (mediaFilePicker == null) {
    return;
  }
  if (mediaFilePicker.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && mediaFilePicker.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final mediaFilePickerData =
      getMediaFilePickerFirestoreData(mediaFilePicker, forFieldValue);
  final nestedData =
      mediaFilePickerData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = mediaFilePicker.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getMediaFilePickerFirestoreData(
  MediaFilePickerStruct? mediaFilePicker, [
  bool forFieldValue = false,
]) {
  if (mediaFilePicker == null) {
    return {};
  }
  final firestoreData = mapToFirestore(mediaFilePicker.toMap());

  // Handle nested data for "position" field.
  addMediaPositionStructData(
    firestoreData,
    mediaFilePicker.hasPosition() ? mediaFilePicker.position : null,
    'position',
    forFieldValue,
  );

  // Add any Firestore field values
  mapToFirestore(mediaFilePicker.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getMediaFilePickerListFirestoreData(
  List<MediaFilePickerStruct>? mediaFilePickers,
) =>
    mediaFilePickers
        ?.map((e) => getMediaFilePickerFirestoreData(e, true))
        .toList() ??
    [];
