/// Drop-in replacement for the parts of `cloud_firestore` the app uses,
/// backed by the Melodio API server (REST for reads/writes, WebSocket for
/// `snapshots()`). Class and method names match cloud_firestore so the
/// generated FlutterFlow code keeps working with only an import change.
library;

import 'dart:async';
import 'dart:math';

import 'api_client.dart';
import 'realtime.dart';

// ---------------------------------------------------------------- values

class Timestamp implements Comparable<Timestamp> {
  Timestamp(this.seconds, this.nanoseconds);

  factory Timestamp.fromDate(DateTime date) =>
      Timestamp.fromMicrosecondsSinceEpoch(date.microsecondsSinceEpoch);

  factory Timestamp.fromMillisecondsSinceEpoch(int ms) =>
      Timestamp.fromMicrosecondsSinceEpoch(ms * 1000);

  factory Timestamp.fromMicrosecondsSinceEpoch(int us) {
    final seconds = (us / 1000000).floor();
    return Timestamp(seconds, (us - seconds * 1000000) * 1000);
  }

  factory Timestamp.now() => Timestamp.fromDate(DateTime.now());

  final int seconds;
  final int nanoseconds;

  int get millisecondsSinceEpoch => seconds * 1000 + nanoseconds ~/ 1000000;
  int get microsecondsSinceEpoch => seconds * 1000000 + nanoseconds ~/ 1000;

  DateTime toDate() => DateTime.fromMicrosecondsSinceEpoch(microsecondsSinceEpoch);

  @override
  int compareTo(Timestamp other) => seconds != other.seconds
      ? seconds.compareTo(other.seconds)
      : nanoseconds.compareTo(other.nanoseconds);

  @override
  bool operator ==(Object other) =>
      other is Timestamp && other.seconds == seconds && other.nanoseconds == nanoseconds;

  @override
  int get hashCode => Object.hash(seconds, nanoseconds);

  @override
  String toString() => 'Timestamp(seconds=$seconds, nanoseconds=$nanoseconds)';
}

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);
  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

class SetOptions {
  const SetOptions({this.merge = false});
  final bool merge;
}

/// Write-time transforms (sent as {"$op": ...}).
class FieldValue {
  const FieldValue._(this._json);
  final Map<String, dynamic> _json;

  static FieldValue delete() => const FieldValue._({r'$op': 'delete'});
  static FieldValue serverTimestamp() => const FieldValue._({r'$op': 'serverTimestamp'});
  static FieldValue increment(num by) => FieldValue._({r'$op': 'increment', 'by': by});
  static FieldValue arrayUnion(List<dynamic> elements) =>
      FieldValue._({r'$op': 'arrayUnion', 'elements': elements.map(_encode).toList()});
  static FieldValue arrayRemove(List<dynamic> elements) =>
      FieldValue._({r'$op': 'arrayRemove', 'elements': elements.map(_encode).toList()});
}

class FirebaseException implements Exception {
  FirebaseException({required this.plugin, this.code = 'unknown', this.message});
  final String plugin;
  final String code;
  final String? message;

  @override
  String toString() => '[$plugin/$code] ${message ?? ''}';
}

FirebaseException _wrap(Object e) => e is ApiException
    ? FirebaseException(plugin: 'cloud_firestore', code: e.code, message: e.message)
    : FirebaseException(plugin: 'cloud_firestore', code: 'unavailable', message: '$e');

Future<T> _guard<T>(Future<T> Function() fn) async {
  try {
    return await fn();
  } catch (e) {
    throw _wrap(e);
  }
}

// ---------------------------------------------------------------- encoding

/// Dart value -> wire JSON.
dynamic _encode(dynamic v) {
  if (v == null || v is String || v is bool || v is num) return v;
  if (v is DateTime) return {r'$ts': v.toUtc().toIso8601String()};
  if (v is Timestamp) return {r'$ts': v.toDate().toUtc().toIso8601String()};
  if (v is DocumentReference) return {r'$ref': v.path};
  if (v is GeoPoint) {
    return {
      r'$geo': {'lat': v.latitude, 'lng': v.longitude}
    };
  }
  if (v is FieldValue) return v._json;
  if (v is Map) return v.map((k, e) => MapEntry(k.toString(), _encode(e)));
  if (v is Iterable) return v.map(_encode).toList();
  throw ArgumentError('Unsupported value for the database: ${v.runtimeType}');
}

bool _hasFieldValue(dynamic v) => v is FieldValue || (v is Map && v.values.any(_hasFieldValue));

/// For update(): nested maps that contain transforms are flattened into
/// dotted keys, which is how Firestore addresses nested fields.
Map<String, dynamic> _flattenTransforms(Map data, [String prefix = '']) {
  final out = <String, dynamic>{};
  data.forEach((k, v) {
    final key = '$prefix$k';
    if (v is Map && v.isNotEmpty && _hasFieldValue(v)) {
      out.addAll(_flattenTransforms(v, '$key.'));
    } else {
      out[key] = v;
    }
  });
  return out;
}

/// Wire JSON -> Dart value (Timestamp, DocumentReference, GeoPoint).
dynamic _decode(dynamic v) {
  if (v is List) return v.map(_decode).toList();
  if (v is Map) {
    if (v.length == 1) {
      if (v[r'$ts'] is String) return Timestamp.fromDate(DateTime.parse(v[r'$ts'] as String));
      if (v[r'$ref'] is String) return FirebaseFirestore.instance.doc(v[r'$ref'] as String);
      final geo = v[r'$geo'];
      if (geo is Map) {
        return GeoPoint((geo['lat'] as num).toDouble(), (geo['lng'] as num).toDouble());
      }
    }
    return v.map<String, dynamic>((k, e) => MapEntry(k as String, _decode(e)));
  }
  return v;
}

// ---------------------------------------------------------------- entry point

class FirebaseFirestore {
  FirebaseFirestore._();
  static final FirebaseFirestore instance = FirebaseFirestore._();

  CollectionReference<Map<String, dynamic>> collection(String path) =>
      CollectionReference._(_trim(path));

  DocumentReference<Map<String, dynamic>> doc(String path) => DocumentReference._(_trim(path));

  /// Query over every sub-collection with this id (e.g. all users' 'Artist').
  Query<Map<String, dynamic>> collectionGroup(String collectionId) => Query._(collectionId);
}

String _trim(String path) => path.replaceAll(RegExp(r'^/+|/+$'), '');

const _idChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
final _random = Random.secure();
String _autoId() => List.generate(20, (_) => _idChars[_random.nextInt(_idChars.length)]).join();

// ---------------------------------------------------------------- references

class DocumentReference<T extends Object?> {
  DocumentReference._(this.path);

  /// e.g. 'User/abc' or 'User/abc/Artist/xyz'.
  final String path;

  String get id => path.split('/').last;

  CollectionReference<T> get parent =>
      CollectionReference._(path.substring(0, path.lastIndexOf('/')));

  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      CollectionReference._('$path/${_trim(collectionPath)}');

  Future<DocumentSnapshot<T>> get([Object? options]) => _guard(() async {
        final json =
            await ApiClient.instance.request('GET', '/v1/docs/$path') as Map<String, dynamic>;
        return DocumentSnapshot<T>._(this, json['doc'] as Map<String, dynamic>?);
      });

  Stream<DocumentSnapshot<T>> snapshots({bool includeMetadataChanges = false}) =>
      RealtimeClient.instance
          .listen(doc: path)
          .map((m) => DocumentSnapshot<T>._(this, m['doc'] as Map<String, dynamic>?))
          .handleError((Object e) => throw _wrap(e));

  Future<void> set(Object? data, [SetOptions? options]) => _guard(() async {
        await ApiClient.instance.request(
          'PUT',
          '/v1/docs/$path',
          query: options?.merge == true ? {'merge': 'true'} : null,
          body: {'data': _encode(data ?? <String, dynamic>{})},
        );
      });

  Future<void> update(Map<Object, Object?> data) => _guard(() async {
        await ApiClient.instance.request(
          'PATCH',
          '/v1/docs/$path',
          body: {'data': _encode(_flattenTransforms(data))},
        );
      });

  Future<void> delete() => _guard(() async {
        await ApiClient.instance.request('DELETE', '/v1/docs/$path');
      });

  @override
  bool operator ==(Object other) => other is DocumentReference && other.path == path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'DocumentReference($path)';
}

// ---------------------------------------------------------------- snapshots

class DocumentSnapshot<T extends Object?> {
  DocumentSnapshot._(this.reference, Map<String, dynamic>? doc, [this._position])
      : _data = doc == null ? null : _decode(doc['data']) as Map<String, dynamic>;

  final DocumentReference<T> reference;
  final Map<String, dynamic>? _data;

  /// Index of this document in the query result it came from (for paging).
  final int? _position;

  String get id => reference.id;
  bool get exists => _data != null;

  T? data() {
    final d = _data;
    return d == null ? null : Map<String, dynamic>.from(d) as T;
  }

  dynamic get(Object field) {
    dynamic node = _data;
    for (final key in field.toString().split('.')) {
      if (node is! Map || !node.containsKey(key)) {
        throw StateError('Field "$field" does not exist in ${reference.path}');
      }
      node = node[key];
    }
    return node;
  }

  dynamic operator [](Object field) => get(field);
}

/// A snapshot of a document returned by a custom API route (e.g. /v1/feed).
DocumentSnapshot<Map<String, dynamic>> documentSnapshotFromApi(Map<String, dynamic> doc) =>
    DocumentSnapshot<Map<String, dynamic>>._(
      DocumentReference<Map<String, dynamic>>._(doc['path'] as String),
      doc,
    );

class QueryDocumentSnapshot<T extends Object?> extends DocumentSnapshot<T> {
  QueryDocumentSnapshot._(super.reference, super.doc, super.position) : super._();

  @override
  T data() => super.data() as T;
}

class QuerySnapshot<T extends Object?> {
  QuerySnapshot._(this.docs);
  final List<QueryDocumentSnapshot<T>> docs;
  int get size => docs.length;
}

class AggregateQuerySnapshot {
  AggregateQuerySnapshot._(this.count);
  final int? count;
}

class AggregateQuery {
  AggregateQuery._(this._query);
  final Query _query;

  Future<AggregateQuerySnapshot> get([Object? source]) => _guard(() async {
        final json = await ApiClient.instance.request('POST', '/v1/count', body: _query._toJson())
            as Map<String, dynamic>;
        return AggregateQuerySnapshot._((json['count'] as num).toInt());
      });
}

// ---------------------------------------------------------------- queries

/// A single condition, also usable as `Filter(field, whereIn: [...])`.
class Filter {
  Filter(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) : _conditions = _conditionsFor(
          field.toString(),
          isEqualTo: isEqualTo,
          isNotEqualTo: isNotEqualTo,
          isLessThan: isLessThan,
          isLessThanOrEqualTo: isLessThanOrEqualTo,
          isGreaterThan: isGreaterThan,
          isGreaterThanOrEqualTo: isGreaterThanOrEqualTo,
          arrayContains: arrayContains,
          arrayContainsAny: arrayContainsAny,
          whereIn: whereIn,
          whereNotIn: whereNotIn,
          isNull: isNull,
        );

  final List<Map<String, dynamic>> _conditions;
}

/// Like cloud_firestore, a parameter left null adds no condition.
List<Map<String, dynamic>> _conditionsFor(
  String field, {
  Object? isEqualTo,
  Object? isNotEqualTo,
  Object? isLessThan,
  Object? isLessThanOrEqualTo,
  Object? isGreaterThan,
  Object? isGreaterThanOrEqualTo,
  Object? arrayContains,
  Iterable<Object?>? arrayContainsAny,
  Iterable<Object?>? whereIn,
  Iterable<Object?>? whereNotIn,
  bool? isNull,
}) {
  final out = <Map<String, dynamic>>[];
  void add(String op, Object? value) =>
      out.add({'field': field, 'op': op, 'value': _encode(value)});
  if (isEqualTo != null) add('==', isEqualTo);
  if (isNotEqualTo != null) add('!=', isNotEqualTo);
  if (isLessThan != null) add('<', isLessThan);
  if (isLessThanOrEqualTo != null) add('<=', isLessThanOrEqualTo);
  if (isGreaterThan != null) add('>', isGreaterThan);
  if (isGreaterThanOrEqualTo != null) add('>=', isGreaterThanOrEqualTo);
  if (arrayContains != null) add('array-contains', arrayContains);
  if (arrayContainsAny != null) add('array-contains-any', arrayContainsAny.toList());
  if (whereIn != null) add('in', whereIn.toList());
  if (whereNotIn != null) add('not-in', whereNotIn.toList());
  if (isNull != null) add(isNull ? '==' : '!=', null);
  return out;
}

class Query<T extends Object?> {
  Query._(
    this._collection, {
    List<Map<String, dynamic>> where = const [],
    List<Map<String, dynamic>> orderBy = const [],
    int? limit,
    int? offset,
  })  : _where = where,
        _orderBy = orderBy,
        _limit = limit,
        _offset = offset;

  /// Collection path ('Post', 'User/abc/Artist') or collection-group id ('Artist').
  final String _collection;
  final List<Map<String, dynamic>> _where;
  final List<Map<String, dynamic>> _orderBy;
  final int? _limit;
  final int? _offset;

  Query<T> _copy({
    List<Map<String, dynamic>>? where,
    List<Map<String, dynamic>>? orderBy,
    int? limit,
    int? offset,
  }) =>
      Query<T>._(
        _collection,
        where: where ?? _where,
        orderBy: orderBy ?? _orderBy,
        limit: limit ?? _limit,
        offset: offset ?? _offset,
      );

  Query<T> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) {
    final conditions = field is Filter
        ? field._conditions
        : _conditionsFor(
            field.toString(),
            isEqualTo: isEqualTo,
            isNotEqualTo: isNotEqualTo,
            isLessThan: isLessThan,
            isLessThanOrEqualTo: isLessThanOrEqualTo,
            isGreaterThan: isGreaterThan,
            isGreaterThanOrEqualTo: isGreaterThanOrEqualTo,
            arrayContains: arrayContains,
            arrayContainsAny: arrayContainsAny,
            whereIn: whereIn,
            whereNotIn: whereNotIn,
            isNull: isNull,
          );
    return _copy(where: [..._where, ...conditions]);
  }

  Query<T> orderBy(Object field, {bool descending = false}) => _copy(orderBy: [
        ..._orderBy,
        {'field': field.toString(), 'direction': descending ? 'desc' : 'asc'},
      ]);

  Query<T> limit(int limit) => _copy(limit: limit);

  /// Continues after a document from a previous page of this same query.
  Query<T> startAfterDocument(DocumentSnapshot<Object?> doc) =>
      _copy(offset: (doc._position ?? -1) + 1);

  AggregateQuery count() => AggregateQuery._(this);

  Map<String, dynamic> _toJson() => {
        'collection': _collection,
        'where': _where,
        'orderBy': _orderBy,
        if (_limit != null) 'limit': _limit,
        if (_offset != null) 'offset': _offset,
      };

  QuerySnapshot<T> _snapshot(List<dynamic> docs) {
    final base = _offset ?? 0;
    var i = 0;
    return QuerySnapshot<T>._([
      for (final d in docs.cast<Map<String, dynamic>>())
        QueryDocumentSnapshot<T>._(
          DocumentReference<T>._(d['path'] as String),
          d,
          base + i++,
        ),
    ]);
  }

  Future<QuerySnapshot<T>> get([Object? options]) => _guard(() async {
        final json = await ApiClient.instance.request('POST', '/v1/query', body: _toJson())
            as Map<String, dynamic>;
        return _snapshot(json['docs'] as List<dynamic>);
      });

  Stream<QuerySnapshot<T>> snapshots({bool includeMetadataChanges = false}) =>
      RealtimeClient.instance
          .listen(query: _toJson())
          .map((m) => _snapshot(m['docs'] as List<dynamic>))
          .handleError((Object e) => throw _wrap(e));

  @override
  String toString() => 'Query(${_toJson()})';
}

class CollectionReference<T extends Object?> extends Query<T> {
  CollectionReference._(super.path) : super._();

  String get path => _collection;
  String get id => path.split('/').last;

  DocumentReference<Map<String, dynamic>>? get parent {
    final i = path.lastIndexOf('/');
    return i < 0 ? null : DocumentReference._(path.substring(0, i));
  }

  /// A reference to a new (auto id) or existing document.
  DocumentReference<T> doc([String? id]) => DocumentReference<T>._('$path/${id ?? _autoId()}');

  Future<DocumentReference<T>> add(T data) => _guard(() async {
        final json = await ApiClient.instance.request(
          'POST',
          '/v1/collections/$path',
          body: {'data': _encode(data)},
        ) as Map<String, dynamic>;
        return DocumentReference<T>._(json['path'] as String);
      });
}
