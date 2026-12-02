// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class AudiosStruct extends FFFirebaseStruct {
  AudiosStruct({
    String? soundUrl,
    int? order,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _soundUrl = soundUrl,
        _order = order,
        super(firestoreUtilData);

  // "soundUrl" field.
  String? _soundUrl;
  String get soundUrl => _soundUrl ?? '';
  set soundUrl(String? val) => _soundUrl = val;

  bool hasSoundUrl() => _soundUrl != null;

  // "order" field.
  int? _order;
  int get order => _order ?? 0;
  set order(int? val) => _order = val;

  void incrementOrder(int amount) => order = order + amount;

  bool hasOrder() => _order != null;

  static AudiosStruct fromMap(Map<String, dynamic> data) => AudiosStruct(
        soundUrl: data['soundUrl'] as String?,
        order: castToType<int>(data['order']),
      );

  static AudiosStruct? maybeFromMap(dynamic data) =>
      data is Map ? AudiosStruct.fromMap(data.cast<String, dynamic>()) : null;

  Map<String, dynamic> toMap() => {
        'soundUrl': _soundUrl,
        'order': _order,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'soundUrl': serializeParam(
          _soundUrl,
          ParamType.String,
        ),
        'order': serializeParam(
          _order,
          ParamType.int,
        ),
      }.withoutNulls;

  static AudiosStruct fromSerializableMap(Map<String, dynamic> data) =>
      AudiosStruct(
        soundUrl: deserializeParam(
          data['soundUrl'],
          ParamType.String,
          false,
        ),
        order: deserializeParam(
          data['order'],
          ParamType.int,
          false,
        ),
      );

  @override
  String toString() => 'AudiosStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is AudiosStruct &&
        soundUrl == other.soundUrl &&
        order == other.order;
  }

  @override
  int get hashCode => const ListEquality().hash([soundUrl, order]);
}

AudiosStruct createAudiosStruct({
  String? soundUrl,
  int? order,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    AudiosStruct(
      soundUrl: soundUrl,
      order: order,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

AudiosStruct? updateAudiosStruct(
  AudiosStruct? audios, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    audios
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addAudiosStructData(
  Map<String, dynamic> firestoreData,
  AudiosStruct? audios,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (audios == null) {
    return;
  }
  if (audios.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && audios.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final audiosData = getAudiosFirestoreData(audios, forFieldValue);
  final nestedData = audiosData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = audios.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getAudiosFirestoreData(
  AudiosStruct? audios, [
  bool forFieldValue = false,
]) {
  if (audios == null) {
    return {};
  }
  final firestoreData = mapToFirestore(audios.toMap());

  // Add any Firestore field values
  mapToFirestore(audios.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getAudiosListFirestoreData(
  List<AudiosStruct>? audioss,
) =>
    audioss?.map((e) => getAudiosFirestoreData(e, true)).toList() ?? [];
