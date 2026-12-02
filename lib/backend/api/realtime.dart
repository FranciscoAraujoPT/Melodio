import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'api_client.dart';

/// One shared WebSocket to `/v1/listen` carrying every live subscription
/// (documents and queries). Reconnects with backoff and re-subscribes.
class RealtimeClient {
  RealtimeClient._() {
    // A new identity (sign in / sign out) means reconnecting with it.
    ApiClient.instance.sessionChanges.listen((s) {
      if (s?.uid != _connectedUid) _reconnect();
    });
  }
  static final RealtimeClient instance = RealtimeClient._();

  final _subs = <String, _Subscription>{};
  WebSocketChannel? _channel;
  StreamSubscription? _channelSub;
  String? _connectedUid;
  int _nextId = 0;
  int _attempt = 0;
  Timer? _retryTimer;
  Timer? _idleTimer;

  /// Subscribes to a document (`doc`) or a query (`query`, same body as POST /v1/query).
  /// Each emitted value is the raw snapshot message from the server.
  ///
  /// Like Firestore's snapshots(), the stream can be listened to several times
  /// (FlutterFlow does `.first` and then builds a StreamBuilder on the same
  /// stream). All listeners share one server subscription, and a new listener
  /// immediately gets the latest snapshot.
  Stream<Map<String, dynamic>> listen({String? doc, Map<String, dynamic>? query}) {
    Map<String, dynamic>? latest;
    final shared = _shared(doc: doc, query: query, onValue: (v) => latest = v);
    return Stream.multi((listener) {
      if (latest != null) listener.add(latest!);
      final sub = shared.listen(listener.add, onError: listener.addError, onDone: listener.close);
      listener.onCancel = sub.cancel;
    });
  }

  Stream<Map<String, dynamic>> _shared({
    String? doc,
    Map<String, dynamic>? query,
    required void Function(Map<String, dynamic>) onValue,
  }) {
    late final StreamController<Map<String, dynamic>> controller;
    final id = 's${_nextId++}';
    controller = StreamController<Map<String, dynamic>>.broadcast(
      onListen: () {
        _subs[id] = _Subscription(
          {
            'type': 'subscribe',
            'id': id,
            if (doc != null) 'doc': doc,
            if (query != null) 'query': query
          },
          controller,
          onValue,
        );
        _idleTimer?.cancel();
        if (_channel == null) {
          _connect();
        } else {
          _send(_subs[id]!.message);
        }
      },
      onCancel: () {
        if (_subs.remove(id) != null) _send({'type': 'unsubscribe', 'id': id});
        if (_subs.isEmpty) {
          // Keep the socket briefly in case the screen re-subscribes.
          _idleTimer = Timer(const Duration(seconds: 30), _disconnect);
        }
      },
    );
    return controller.stream;
  }

  void _send(Map<String, dynamic> msg) {
    try {
      _channel?.sink.add(jsonEncode(msg));
    } catch (e) {
      debugPrint('Realtime send failed: $e');
    }
  }

  Future<void> _connect() async {
    _retryTimer?.cancel();
    if (_subs.isEmpty) return;
    final wsUrl = '${apiBaseUrl.replaceFirst(RegExp('^http'), 'ws')}/v1/listen';
    final token = await ApiClient.instance.accessToken();
    _connectedUid = ApiClient.instance.session?.uid;
    final channel = WebSocketChannel.connect(Uri.parse(wsUrl));
    _channel = channel;
    _channelSub = channel.stream.listen(
      _onMessage,
      onError: (e) => _onClosed(channel, e),
      onDone: () => _onClosed(channel, null),
    );
    try {
      await channel.ready;
    } catch (e) {
      _onClosed(channel, e);
      return;
    }
    if (_channel != channel) return;
    _attempt = 0;
    if (token != null) _send({'type': 'auth', 'token': token});
    for (final sub in _subs.values) {
      _send(sub.message);
    }
  }

  void _onMessage(dynamic raw) {
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw as String) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final id = msg['id'] as String?;
    final sub = id == null ? null : _subs[id];
    switch (msg['type']) {
      case 'snapshot':
        if (sub != null) {
          sub.onValue(msg);
          sub.controller.add(msg);
        }
      case 'error':
        final error = (msg['error'] as Map?) ?? const {};
        final exception = ApiException(
          error['code'] == 'permission-denied' ? 403 : 400,
          error['code'] as String? ?? 'unknown',
          error['message'] as String? ?? 'Listener failed.',
        );
        if (sub != null) {
          _subs.remove(id);
          sub.controller.addError(exception);
          sub.controller.close();
        } else if (exception.code == 'invalid-token') {
          // Token rejected: refresh it and reconnect.
          ApiClient.instance.refreshSession().then((_) => _reconnect());
        }
    }
  }

  void _onClosed(WebSocketChannel channel, Object? error) {
    if (_channel != channel) return;
    _channel = null;
    _channelSub?.cancel();
    if (_subs.isEmpty) return;
    final delay = Duration(milliseconds: min(30000, 500 * pow(2, _attempt++).toInt()));
    debugPrint('Realtime connection lost (${error ?? 'closed'}); retrying in $delay');
    _retryTimer = Timer(delay, _connect);
  }

  void _disconnect() {
    final channel = _channel;
    _channel = null;
    _channelSub?.cancel();
    channel?.sink.close();
  }

  void _reconnect() {
    _disconnect();
    _attempt = 0;
    if (_subs.isNotEmpty) _connect();
  }
}

class _Subscription {
  _Subscription(this.message, this.controller, this.onValue);
  final Map<String, dynamic> message;
  final StreamController<Map<String, dynamic>> controller;
  final void Function(Map<String, dynamic>) onValue;
}
