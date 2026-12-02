// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class VideosStruct extends FFFirebaseStruct {
  VideosStruct({
    String? videoUrl,
    int? order,
    String? thumbnail,
    MediaPositionStruct? position,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _videoUrl = videoUrl,
        _order = order,
        _thumbnail = thumbnail,
        _position = position,
        super(firestoreUtilData);

  // "videoUrl" field.
  String? _videoUrl;
  String get videoUrl => _videoUrl ?? '';
  set videoUrl(String? val) => _videoUrl = val;

  bool hasVideoUrl() => _videoUrl != null;

  // "order" field.
  int? _order;
  int get order => _order ?? 0;
  set order(int? val) => _order = val;

  void incrementOrder(int amount) => order = order + amount;

  bool hasOrder() => _order != null;

  // "thumbnail" field.
  String? _thumbnail;
  String get thumbnail => _thumbnail ?? '';
  set thumbnail(String? val) => _thumbnail = val;

  bool hasThumbnail() => _thumbnail != null;

  // "position" field.
  MediaPositionStruct? _position;
  MediaPositionStruct get position => _position ?? MediaPositionStruct();
  set position(MediaPositionStruct? val) => _position = val;

  void updatePosition(Function(MediaPositionStruct) updateFn) {
    updateFn(_position ??= MediaPositionStruct());
  }

  bool hasPosition() => _position != null;

  static VideosStruct fromMap(Map<String, dynamic> data) => VideosStruct(
        videoUrl: data['videoUrl'] as String?,
        order: castToType<int>(data['order']),
        thumbnail: data['thumbnail'] as String?,
        position: data['position'] is MediaPositionStruct
            ? data['position']
            : MediaPositionStruct.maybeFromMap(data['position']),
      );

  static VideosStruct? maybeFromMap(dynamic data) =>
      data is Map ? VideosStruct.fromMap(data.cast<String, dynamic>()) : null;

  Map<String, dynamic> toMap() => {
        'videoUrl': _videoUrl,
        'order': _order,
        'thumbnail': _thumbnail,
        'position': _position?.toMap(),
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'videoUrl': serializeParam(
          _videoUrl,
          ParamType.String,
        ),
        'order': serializeParam(
          _order,
          ParamType.int,
        ),
        'thumbnail': serializeParam(
          _thumbnail,
          ParamType.String,
        ),
        'position': serializeParam(
          _position,
          ParamType.DataStruct,
        ),
      }.withoutNulls;

  static VideosStruct fromSerializableMap(Map<String, dynamic> data) =>
      VideosStruct(
        videoUrl: deserializeParam(
          data['videoUrl'],
          ParamType.String,
          false,
        ),
        order: deserializeParam(
          data['order'],
          ParamType.int,
          false,
        ),
        thumbnail: deserializeParam(
          data['thumbnail'],
          ParamType.String,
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
  String toString() => 'VideosStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is VideosStruct &&
        videoUrl == other.videoUrl &&
        order == other.order &&
        thumbnail == other.thumbnail &&
        position == other.position;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([videoUrl, order, thumbnail, position]);
}

VideosStruct createVideosStruct({
  String? videoUrl,
  int? order,
  String? thumbnail,
  MediaPositionStruct? position,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    VideosStruct(
      videoUrl: videoUrl,
      order: order,
      thumbnail: thumbnail,
      position: position ?? (clearUnsetFields ? MediaPositionStruct() : null),
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

VideosStruct? updateVideosStruct(
  VideosStruct? videos, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    videos
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addVideosStructData(
  Map<String, dynamic> firestoreData,
  VideosStruct? videos,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (videos == null) {
    return;
  }
  if (videos.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && videos.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final videosData = getVideosFirestoreData(videos, forFieldValue);
  final nestedData = videosData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = videos.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getVideosFirestoreData(
  VideosStruct? videos, [
  bool forFieldValue = false,
]) {
  if (videos == null) {
    return {};
  }
  final firestoreData = mapToFirestore(videos.toMap());

  // Handle nested data for "position" field.
  addMediaPositionStructData(
    firestoreData,
    videos.hasPosition() ? videos.position : null,
    'position',
    forFieldValue,
  );

  // Add any Firestore field values
  mapToFirestore(videos.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getVideosListFirestoreData(
  List<VideosStruct>? videoss,
) =>
    videoss?.map((e) => getVideosFirestoreData(e, true)).toList() ?? [];
