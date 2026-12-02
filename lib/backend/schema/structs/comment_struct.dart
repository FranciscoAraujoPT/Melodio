// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class CommentStruct extends FFFirebaseStruct {
  CommentStruct({
    DocumentReference? authorRef,
    String? commentString,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _authorRef = authorRef,
        _commentString = commentString,
        super(firestoreUtilData);

  // "authorRef" field.
  DocumentReference? _authorRef;
  DocumentReference? get authorRef => _authorRef;
  set authorRef(DocumentReference? val) => _authorRef = val;

  bool hasAuthorRef() => _authorRef != null;

  // "commentString" field.
  String? _commentString;
  String get commentString => _commentString ?? '';
  set commentString(String? val) => _commentString = val;

  bool hasCommentString() => _commentString != null;

  static CommentStruct fromMap(Map<String, dynamic> data) => CommentStruct(
        authorRef: data['authorRef'] as DocumentReference?,
        commentString: data['commentString'] as String?,
      );

  static CommentStruct? maybeFromMap(dynamic data) =>
      data is Map ? CommentStruct.fromMap(data.cast<String, dynamic>()) : null;

  Map<String, dynamic> toMap() => {
        'authorRef': _authorRef,
        'commentString': _commentString,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'authorRef': serializeParam(
          _authorRef,
          ParamType.DocumentReference,
        ),
        'commentString': serializeParam(
          _commentString,
          ParamType.String,
        ),
      }.withoutNulls;

  static CommentStruct fromSerializableMap(Map<String, dynamic> data) =>
      CommentStruct(
        authorRef: deserializeParam(
          data['authorRef'],
          ParamType.DocumentReference,
          false,
          collectionNamePath: ['User'],
        ),
        commentString: deserializeParam(
          data['commentString'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'CommentStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is CommentStruct &&
        authorRef == other.authorRef &&
        commentString == other.commentString;
  }

  @override
  int get hashCode => const ListEquality().hash([authorRef, commentString]);
}

CommentStruct createCommentStruct({
  DocumentReference? authorRef,
  String? commentString,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    CommentStruct(
      authorRef: authorRef,
      commentString: commentString,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

CommentStruct? updateCommentStruct(
  CommentStruct? comment, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    comment
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addCommentStructData(
  Map<String, dynamic> firestoreData,
  CommentStruct? comment,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (comment == null) {
    return;
  }
  if (comment.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && comment.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final commentData = getCommentFirestoreData(comment, forFieldValue);
  final nestedData = commentData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = comment.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getCommentFirestoreData(
  CommentStruct? comment, [
  bool forFieldValue = false,
]) {
  if (comment == null) {
    return {};
  }
  final firestoreData = mapToFirestore(comment.toMap());

  // Add any Firestore field values
  mapToFirestore(comment.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getCommentListFirestoreData(
  List<CommentStruct>? comments,
) =>
    comments?.map((e) => getCommentFirestoreData(e, true)).toList() ?? [];
