import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stream_transform/stream_transform.dart';

import '/backend/api/api_client.dart';
import '/backend/backend.dart';
import '../base_auth_user_provider.dart';
import 'api_auth_manager.dart';

export 'api_auth_manager.dart';

final _authManager = ApiAuthManager();
ApiAuthManager get authManager => _authManager;

String get currentUserEmail => currentUserDocument?.email ?? currentUser?.email ?? '';

String get currentUserUid => currentUser?.uid ?? '';

String get currentUserDisplayName =>
    currentUserDocument?.displayName ?? currentUser?.displayName ?? '';

String get currentUserPhoto => currentUserDocument?.photoUrl ?? currentUser?.photoUrl ?? '';

String get currentPhoneNumber => currentUserDocument?.phoneNumber ?? currentUser?.phoneNumber ?? '';

/// The API access token (refreshed automatically by [ApiClient]).
String get currentJwtToken => ApiClient.instance.session?.accessToken ?? '';

bool get currentUserEmailVerified => currentUser?.emailVerified ?? false;

/// Kept for compatibility: emits whenever the session (and its token) changes.
final jwtTokenStream =
    ApiClient.instance.sessionChanges.map((s) => s?.accessToken).asBroadcastStream();

DocumentReference? get currentUserReference =>
    loggedIn ? UserRecord.collection.doc(currentUser!.uid) : null;

UserRecord? currentUserDocument;

Stream<String> _uidStream() async* {
  yield ApiClient.instance.session?.uid ?? '';
  yield* ApiClient.instance.sessionChanges.map((s) => s?.uid ?? '');
}

final authenticatedUserStream = _uidStream()
    .distinct()
    .switchMap(
      (uid) => uid.isEmpty
          ? Stream<UserRecord?>.value(null)
          : UserRecord.getDocument(UserRecord.collection.doc(uid)).handleError((_) {}),
    )
    .map((user) {
  currentUserDocument = user;
  return currentUserDocument;
}).asBroadcastStream();

class AuthUserStreamWidget extends StatelessWidget {
  const AuthUserStreamWidget({Key? key, required this.builder}) : super(key: key);

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: authenticatedUserStream,
        builder: (context, _) => builder(context),
      );
}
