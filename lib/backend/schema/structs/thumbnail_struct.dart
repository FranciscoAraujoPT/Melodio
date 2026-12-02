// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ThumbnailStruct extends FFFirebaseStruct {
  ThumbnailStruct({
    String? image,
    bool? isVideo,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _image = image,
        _isVideo = isVideo,
        super(firestoreUtilData);

  // "image" field.
  String? _image;
  String get image => _image ?? '';
  set image(String? val) => _image = val;

  bool hasImage() => _image != null;

  // "isVideo" field.
  bool? _isVideo;
  bool get isVideo => _isVideo ?? false;
  set isVideo(bool? val) => _isVideo = val;

  bool hasIsVideo() => _isVideo != null;

  static ThumbnailStruct fromMap(Map<String, dynamic> data) => ThumbnailStruct(
        image: data['image'] as String?,
        isVideo: data['isVideo'] as bool?,
      );

  static ThumbnailStruct? maybeFromMap(dynamic data) => data is Map
      ? ThumbnailStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'image': _image,
        'isVideo': _isVideo,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'image': serializeParam(
          _image,
          ParamType.String,
        ),
        'isVideo': serializeParam(
          _isVideo,
          ParamType.bool,
        ),
      }.withoutNulls;

  static ThumbnailStruct fromSerializableMap(Map<String, dynamic> data) =>
      ThumbnailStruct(
        image: deserializeParam(
          data['image'],
          ParamType.String,
          false,
        ),
        isVideo: deserializeParam(
          data['isVideo'],
          ParamType.bool,
          false,
        ),
      );

  @override
  String toString() => 'ThumbnailStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ThumbnailStruct &&
        image == other.image &&
        isVideo == other.isVideo;
  }

  @override
  int get hashCode => const ListEquality().hash([image, isVideo]);
}

ThumbnailStruct createThumbnailStruct({
  String? image,
  bool? isVideo,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    ThumbnailStruct(
      image: image,
      isVideo: isVideo,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

ThumbnailStruct? updateThumbnailStruct(
  ThumbnailStruct? thumbnail, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    thumbnail
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addThumbnailStructData(
  Map<String, dynamic> firestoreData,
  ThumbnailStruct? thumbnail,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (thumbnail == null) {
    return;
  }
  if (thumbnail.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && thumbnail.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final thumbnailData = getThumbnailFirestoreData(thumbnail, forFieldValue);
  final nestedData = thumbnailData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = thumbnail.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getThumbnailFirestoreData(
  ThumbnailStruct? thumbnail, [
  bool forFieldValue = false,
]) {
  if (thumbnail == null) {
    return {};
  }
  final firestoreData = mapToFirestore(thumbnail.toMap());

  // Add any Firestore field values
  mapToFirestore(thumbnail.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getThumbnailListFirestoreData(
  List<ThumbnailStruct>? thumbnails,
) =>
    thumbnails?.map((e) => getThumbnailFirestoreData(e, true)).toList() ?? [];
