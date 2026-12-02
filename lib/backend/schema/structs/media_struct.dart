// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class MediaStruct extends FFFirebaseStruct {
  MediaStruct({
    List<ImagesStruct>? images,
    List<VideosStruct>? videos,
    List<AudiosStruct>? sounds,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _images = images,
        _videos = videos,
        _sounds = sounds,
        super(firestoreUtilData);

  // "images" field.
  List<ImagesStruct>? _images;
  List<ImagesStruct> get images => _images ?? const [];
  set images(List<ImagesStruct>? val) => _images = val;

  void updateImages(Function(List<ImagesStruct>) updateFn) {
    updateFn(_images ??= []);
  }

  bool hasImages() => _images != null;

  // "videos" field.
  List<VideosStruct>? _videos;
  List<VideosStruct> get videos => _videos ?? const [];
  set videos(List<VideosStruct>? val) => _videos = val;

  void updateVideos(Function(List<VideosStruct>) updateFn) {
    updateFn(_videos ??= []);
  }

  bool hasVideos() => _videos != null;

  // "sounds" field.
  List<AudiosStruct>? _sounds;
  List<AudiosStruct> get sounds => _sounds ?? const [];
  set sounds(List<AudiosStruct>? val) => _sounds = val;

  void updateSounds(Function(List<AudiosStruct>) updateFn) {
    updateFn(_sounds ??= []);
  }

  bool hasSounds() => _sounds != null;

  static MediaStruct fromMap(Map<String, dynamic> data) => MediaStruct(
        images: getStructList(
          data['images'],
          ImagesStruct.fromMap,
        ),
        videos: getStructList(
          data['videos'],
          VideosStruct.fromMap,
        ),
        sounds: getStructList(
          data['sounds'],
          AudiosStruct.fromMap,
        ),
      );

  static MediaStruct? maybeFromMap(dynamic data) =>
      data is Map ? MediaStruct.fromMap(data.cast<String, dynamic>()) : null;

  Map<String, dynamic> toMap() => {
        'images': _images?.map((e) => e.toMap()).toList(),
        'videos': _videos?.map((e) => e.toMap()).toList(),
        'sounds': _sounds?.map((e) => e.toMap()).toList(),
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'images': serializeParam(
          _images,
          ParamType.DataStruct,
          isList: true,
        ),
        'videos': serializeParam(
          _videos,
          ParamType.DataStruct,
          isList: true,
        ),
        'sounds': serializeParam(
          _sounds,
          ParamType.DataStruct,
          isList: true,
        ),
      }.withoutNulls;

  static MediaStruct fromSerializableMap(Map<String, dynamic> data) =>
      MediaStruct(
        images: deserializeStructParam<ImagesStruct>(
          data['images'],
          ParamType.DataStruct,
          true,
          structBuilder: ImagesStruct.fromSerializableMap,
        ),
        videos: deserializeStructParam<VideosStruct>(
          data['videos'],
          ParamType.DataStruct,
          true,
          structBuilder: VideosStruct.fromSerializableMap,
        ),
        sounds: deserializeStructParam<AudiosStruct>(
          data['sounds'],
          ParamType.DataStruct,
          true,
          structBuilder: AudiosStruct.fromSerializableMap,
        ),
      );

  @override
  String toString() => 'MediaStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    const listEquality = ListEquality();
    return other is MediaStruct &&
        listEquality.equals(images, other.images) &&
        listEquality.equals(videos, other.videos) &&
        listEquality.equals(sounds, other.sounds);
  }

  @override
  int get hashCode => const ListEquality().hash([
        const ListEquality().hash(images),
        const ListEquality().hash(videos),
        const ListEquality().hash(sounds)
      ]);
}

MediaStruct createMediaStruct({
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    MediaStruct(
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

MediaStruct? updateMediaStruct(
  MediaStruct? media, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    media
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addMediaStructData(
  Map<String, dynamic> firestoreData,
  MediaStruct? media,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (media == null) {
    return;
  }
  if (media.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && media.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final mediaData = getMediaFirestoreData(media, forFieldValue);
  final nestedData = mediaData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = media.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getMediaFirestoreData(
  MediaStruct? media, [
  bool forFieldValue = false,
]) {
  if (media == null) {
    return {};
  }
  final firestoreData = mapToFirestore(media.toMap());

  // Add any Firestore field values
  mapToFirestore(media.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getMediaListFirestoreData(
  List<MediaStruct>? medias,
) =>
    medias?.map((e) => getMediaFirestoreData(e, true)).toList() ?? [];
