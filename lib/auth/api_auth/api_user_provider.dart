import 'dart:async';

import '/backend/api/api_client.dart';
import '../base_auth_user_provider.dart';
import 'auth_exception.dart';

export '../base_auth_user_provider.dart';

/// Signed-in user backed by the Melodio API session.
class MelodioApiUser extends BaseAuthUser {
  MelodioApiUser(this.session);
  ApiSession? session;

  @override
  bool get loggedIn => session != null;

  @override
  AuthUserInfo get authUserInfo => AuthUserInfo(uid: session?.uid, email: session?.email);

  @override
  Future? delete() async {
    await ApiClient.instance.request('DELETE', '/v1/auth/me');
    await ApiClient.instance.setSession(null);
  }

  /// Changing the email needs the password: use [changeEmail].
  @override
  Future? updateEmail(String email) async => throw FirebaseAuthException(
        code: 'requires-recent-login',
        message: 'Confirm your password to change the email.',
      );

  /// Changing the password needs the current one: use [changePassword].
  @override
  Future? updatePassword(String newPassword) async => throw FirebaseAuthException(
        code: 'requires-recent-login',
        message: 'Confirm your current password to change it.',
      );

  // There is no mail server yet, so emails can't be verified.
  @override
  Future? sendEmailVerification() async {}

  @override
  bool get emailVerified => session?.emailVerified ?? false;

  @override
  Future refreshUser() async {
    if (!loggedIn) return;
    final me = await ApiClient.instance.request('GET', '/v1/auth/me') as Map<String, dynamic>;
    final s = session!;
    session = ApiSession(
      uid: s.uid,
      email: me['email'] as String? ?? s.email,
      emailVerified: me['emailVerified'] as bool? ?? s.emailVerified,
      accessToken: s.accessToken,
      refreshToken: s.refreshToken,
      expiresAt: s.expiresAt,
    );
  }
}

/// Emits the current user now and on every sign in / sign out.
Stream<BaseAuthUser> melodioApiUserStream() {
  late final StreamController<BaseAuthUser> controller;
  StreamSubscription? sub;
  String? lastUid;
  var first = true;

  void emit(ApiSession? s) {
    // Token refreshes keep the same user: don't rebuild the app for them.
    if (!first && s?.uid == lastUid) {
      (currentUser as MelodioApiUser?)?.session = s;
      return;
    }
    first = false;
    lastUid = s?.uid;
    currentUser = MelodioApiUser(s);
    controller.add(currentUser!);
  }

  controller = StreamController<BaseAuthUser>(
    onListen: () {
      emit(ApiClient.instance.session);
      sub = ApiClient.instance.sessionChanges.listen(emit);
    },
    onCancel: () => sub?.cancel(),
  );
  return controller.stream.asBroadcastStream();
}
