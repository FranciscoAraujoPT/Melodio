// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class RatingStruct extends FFFirebaseStruct {
  RatingStruct({
    int? avaliation,
    CommentStruct? comments,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _avaliation = avaliation,
        _comments = comments,
        super(firestoreUtilData);

  // "avaliation" field.
  int? _avaliation;
  int get avaliation => _avaliation ?? 0;
  set avaliation(int? val) => _avaliation = val;

  void incrementAvaliation(int amount) => avaliation = avaliation + amount;

  bool hasAvaliation() => _avaliation != null;

  // "comments" field.
  CommentStruct? _comments;
  CommentStruct get comments => _comments ?? CommentStruct();
  set comments(CommentStruct? val) => _comments = val;

  void updateComments(Function(CommentStruct) updateFn) {
    updateFn(_comments ??= CommentStruct());
  }

  bool hasComments() => _comments != null;

  static RatingStruct fromMap(Map<String, dynamic> data) => RatingStruct(
        avaliation: castToType<int>(data['avaliation']),
        comments: data['comments'] is CommentStruct
            ? data['comments']
            : CommentStruct.maybeFromMap(data['comments']),
      );

  static RatingStruct? maybeFromMap(dynamic data) =>
      data is Map ? RatingStruct.fromMap(data.cast<String, dynamic>()) : null;

  Map<String, dynamic> toMap() => {
        'avaliation': _avaliation,
        'comments': _comments?.toMap(),
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'avaliation': serializeParam(
          _avaliation,
          ParamType.int,
        ),
        'comments': serializeParam(
          _comments,
          ParamType.DataStruct,
        ),
      }.withoutNulls;

  static RatingStruct fromSerializableMap(Map<String, dynamic> data) =>
      RatingStruct(
        avaliation: deserializeParam(
          data['avaliation'],
          ParamType.int,
          false,
        ),
        comments: deserializeStructParam(
          data['comments'],
          ParamType.DataStruct,
          false,
          structBuilder: CommentStruct.fromSerializableMap,
        ),
      );

  @override
  String toString() => 'RatingStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is RatingStruct &&
        avaliation == other.avaliation &&
        comments == other.comments;
  }

  @override
  int get hashCode => const ListEquality().hash([avaliation, comments]);
}

RatingStruct createRatingStruct({
  int? avaliation,
  CommentStruct? comments,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    RatingStruct(
      avaliation: avaliation,
      comments: comments ?? (clearUnsetFields ? CommentStruct() : null),
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

RatingStruct? updateRatingStruct(
  RatingStruct? rating, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    rating
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addRatingStructData(
  Map<String, dynamic> firestoreData,
  RatingStruct? rating,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (rating == null) {
    return;
  }
  if (rating.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && rating.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final ratingData = getRatingFirestoreData(rating, forFieldValue);
  final nestedData = ratingData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = rating.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getRatingFirestoreData(
  RatingStruct? rating, [
  bool forFieldValue = false,
]) {
  if (rating == null) {
    return {};
  }
  final firestoreData = mapToFirestore(rating.toMap());

  // Handle nested data for "comments" field.
  addCommentStructData(
    firestoreData,
    rating.hasComments() ? rating.comments : null,
    'comments',
    forFieldValue,
  );

  // Add any Firestore field values
  mapToFirestore(rating.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getRatingListFirestoreData(
  List<RatingStruct>? ratings,
) =>
    ratings?.map((e) => getRatingFirestoreData(e, true)).toList() ?? [];
