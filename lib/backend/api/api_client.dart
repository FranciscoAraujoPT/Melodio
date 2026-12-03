import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Base URL of the Melodio API server.
///
/// Set it at build time with `--dart-define=API_URL=http://192.168.1.10:8080`.
/// Defaults: Android emulator -> 10.0.2.2 (the host machine), others -> localhost.
String get apiBaseUrl {
  const fromEnv = String.fromEnvironment('API_URL');
  if (fromEnv.isNotEmpty) return fromEnv.replaceAll(RegExp(r'/+$'), '');
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080';
  }
  return 'http://localhost:8080';
}

/// Error returned by the API (`{"error": {"code", "message"}}`).
class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message, [this.body]);

  final int statusCode;
  final String code;
  final String message;

  /// Decoded response body, when there was one.
  final dynamic body;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// Signed-in session returned by the auth endpoints.
class ApiSession {
  ApiSession({
    required this.uid,
    required this.email,
    required this.emailVerified,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String uid;
  final String email;
  final bool emailVerified;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  factory ApiSession.fromAuthResponse(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return ApiSession(
      uid: user['uid'] as String,
      email: user['email'] as String? ?? '',
      emailVerified: user['emailVerified'] as bool? ?? false,
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: DateTime.now().add(Duration(seconds: (json['expiresIn'] as num).toInt())),
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'emailVerified': emailVerified,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory ApiSession.fromJson(Map<String, dynamic> json) => ApiSession(
        uid: json['uid'] as String,
        email: json['email'] as String? ?? '',
        emailVerified: json['emailVerified'] as bool? ?? false,
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
      );
}

/// HTTP client for the Melodio API: keeps the session, refreshes tokens and
/// turns error responses into [ApiException]s.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const _sessionKey = 'melodio_api_session';

  final http.Client _http = http.Client();
  final _sessionController = StreamController<ApiSession?>.broadcast();

  ApiSession? _session;
  Future<ApiSession?>? _refreshing;

  ApiSession? get session => _session;

  /// Emits whenever the user signs in, signs out or the token is refreshed.
  Stream<ApiSession?> get sessionChanges => _sessionController.stream;

  /// The session (with its refresh token) is kept in the platform's encrypted
  /// storage on Android/iOS (Keystore/Keychain). On the web there is no such
  /// store, so it stays in the browser's local storage.
  static const _secure = FlutterSecureStorage();

  Future<String?> _readSaved() async {
    if (kIsWeb) return (await SharedPreferences.getInstance()).getString(_sessionKey);
    final value = await _secure.read(key: _sessionKey);
    if (value != null) return value;
    // One-time move of a session saved by older versions in plain preferences.
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getString(_sessionKey);
    if (old != null) {
      await _secure.write(key: _sessionKey, value: old);
      await prefs.remove(_sessionKey);
    }
    return old;
  }

  Future<void> _writeSaved(String? value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      value == null ? await prefs.remove(_sessionKey) : await prefs.setString(_sessionKey, value);
      return;
    }
    value == null
        ? await _secure.delete(key: _sessionKey)
        : await _secure.write(key: _sessionKey, value: value);
  }

  /// Restores the saved session. Call once before runApp().
  Future<void> init() async {
    try {
      final saved = await _readSaved();
      if (saved != null) {
        _session = ApiSession.fromJson(jsonDecode(saved) as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('Could not restore session: $e');
      _session = null;
    }
  }

  Future<void> setSession(ApiSession? session) async {
    _session = session;
    _sessionController.add(session);
    try {
      await _writeSaved(session == null ? null : jsonEncode(session.toJson()));
    } catch (e) {
      debugPrint('Could not save session: $e');
    }
  }

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$apiBaseUrl$path').replace(queryParameters: query);

  /// Returns a valid access token (refreshing it if it is about to expire),
  /// or null when signed out.
  Future<String?> accessToken() async {
    final s = _session;
    if (s == null) return null;
    if (s.expiresAt.isBefore(DateTime.now().add(const Duration(minutes: 1)))) {
      return (await refreshSession())?.accessToken;
    }
    return s.accessToken;
  }

  /// Exchanges the refresh token for a new session. Signs out if it fails.
  Future<ApiSession?> refreshSession() {
    final current = _session;
    if (current == null) return Future.value(null);
    return _refreshing ??= () async {
      try {
        final json = await _send('POST', '/v1/auth/refresh',
            body: {'refreshToken': current.refreshToken}, authenticated: false);
        final next = ApiSession.fromAuthResponse(json as Map<String, dynamic>);
        await setSession(next);
        return next;
      } on ApiException catch (e) {
        if (e.statusCode == 401 || e.statusCode == 400) await setSession(null);
        return null;
      } finally {
        _refreshing = null;
      }
    }();
  }

  /// Sends a JSON request and returns the decoded body.
  Future<dynamic> request(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
  }) async {
    try {
      return await _send(method, path, body: body, query: query, authenticated: authenticated);
    } on ApiException catch (e) {
      // Token expired or was revoked: refresh once and retry.
      if (e.code == 'invalid-token' && authenticated && _session != null) {
        if (await refreshSession() != null) {
          return _send(method, path, body: body, query: query, authenticated: authenticated);
        }
      }
      rethrow;
    }
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    required bool authenticated,
  }) async {
    final headers = <String, String>{};
    if (body != null) headers['content-type'] = 'application/json';
    if (authenticated) {
      final token = await accessToken();
      if (token != null) headers['authorization'] = 'Bearer $token';
    }
    final req = http.Request(method, uri(path, query))..headers.addAll(headers);
    if (body != null) req.body = jsonEncode(body);
    final res = await http.Response.fromStream(await _http.send(req));
    return _decode(res);
  }

  /// Uploads raw bytes (files endpoint).
  Future<dynamic> putBytes(String path, Uint8List bytes, String contentType) async {
    Future<http.Response> send() async {
      final token = await accessToken();
      return _http.put(
        uri(path),
        headers: {
          'content-type': contentType,
          if (token != null) 'authorization': 'Bearer $token',
        },
        body: bytes,
      );
    }

    var res = await send();
    if (res.statusCode == 401 && await refreshSession() != null) res = await send();
    return _decode(res);
  }

  dynamic _decode(http.Response res) {
    dynamic json;
    if (res.body.isNotEmpty) {
      try {
        json = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        json = res.body;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return json;
    final error = json is Map ? json['error'] : null;
    throw ApiException(
      res.statusCode,
      error is Map ? (error['code'] as String? ?? 'unknown') : 'unknown',
      error is Map ? (error['message'] as String? ?? 'Request failed.') : 'Request failed.',
      json,
    );
  }
}
