import 'dart:async';

import 'package:flutter/material.dart';

import '/backend/api/api_client.dart';
import '/backend/backend.dart';
import '../auth_manager.dart';
import '../base_auth_user_provider.dart';
import 'api_user_provider.dart';
import 'auth_exception.dart';
import 'auth_util.dart' show currentUserDocument;

export '../base_auth_user_provider.dart';
export 'auth_exception.dart';

/// Email/password authentication against the Melodio API.
class ApiAuthManager extends AuthManager with EmailSignInManager {
  ApiClient get _api => ApiClient.instance;

  void _showError(
    BuildContext context,
    String errorMsg,
    void Function(String)? onError,
    bool showErrorSnackbar,
  ) {
    if (showErrorSnackbar && context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
    }
    onError?.call(errorMsg);
  }

  @override
  Future signOut() async {
    final refreshToken = _api.session?.refreshToken;
    if (refreshToken != null) {
      try {
        await _api.request('POST', '/v1/auth/logout',
            body: {'refreshToken': refreshToken}, authenticated: false);
      } catch (_) {
        // Signing out locally is enough if the server can't be reached.
      }
    }
    currentUserDocument = null;
    await _api.setSession(null);
  }

  @override
  Future deleteUser(
    BuildContext context, {
    void Function(String)? onError,
    bool showErrorSnackbar = true,
  }) async {
    try {
      if (!loggedIn) {
        print('Error: delete user attempted with no logged in user!');
        return;
      }
      await authCall(() async => currentUser?.delete());
      currentUserDocument = null;
    } on FirebaseAuthException catch (e) {
      _showError(context, 'Error: ${e.message}', onError, showErrorSnackbar);
    }
  }

  @override
  Future updateEmail({
    required String email,
    required BuildContext context,
    void Function(String)? onError,
    bool showErrorSnackbar = true,
  }) async {
    try {
      await authCall(() async => currentUser?.updateEmail(email));
    } on FirebaseAuthException catch (e) {
      _showError(context, 'Error: ${e.message}', onError, showErrorSnackbar);
    }
  }

  /// Changes the email after checking the password. Returns true on success.
  Future<bool> changeEmail({required String password, required String newEmail}) async {
    try {
      final json = await authCall(() => _api.request('POST', '/v1/auth/email',
          body: {'password': password, 'newEmail': newEmail})) as Map<String, dynamic>;
      await _api.setSession(ApiSession.fromAuthResponse(json));
      await updateUserDocument(email: newEmail.trim().toLowerCase());
      return true;
    } on FirebaseAuthException catch (e) {
      print('Change email failed: $e');
      return false;
    }
  }

  /// Changes the password after checking the current one. Returns true on success.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final json = await authCall(() => _api.request('POST', '/v1/auth/password',
          body: {'currentPassword': currentPassword, 'newPassword': newPassword}));
      await _api.setSession(ApiSession.fromAuthResponse(json as Map<String, dynamic>));
      return true;
    } on FirebaseAuthException catch (e) {
      print('Change password failed: $e');
      return false;
    }
  }

  @override
  Future resetPassword({
    required String email,
    required BuildContext context,
    void Function(String)? onError,
    bool showErrorSnackbar = true,
  }) async {
    try {
      await authCall(() => _api.request('POST', '/v1/auth/password-reset',
          body: {'email': email}, authenticated: false));
    } on FirebaseAuthException catch (e) {
      _showError(context, 'Error: ${e.message}', onError, showErrorSnackbar);
      return null;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent')),
      );
    }
  }

  @override
  Future<BaseAuthUser?> signInWithEmail(
    BuildContext context,
    String email,
    String password, {
    void Function(String)? onError,
    bool showErrorSnackbar = true,
  }) =>
      _signInOrCreateAccount(context, '/v1/auth/login', email, password,
          onError: onError, showErrorSnackbar: showErrorSnackbar);

  @override
  Future<BaseAuthUser?> createAccountWithEmail(
    BuildContext context,
    String email,
    String password, {
    void Function(String)? onError,
    bool showErrorSnackbar = true,
  }) =>
      _signInOrCreateAccount(context, '/v1/auth/signup', email, password,
          onError: onError, showErrorSnackbar: showErrorSnackbar);

  Future<BaseAuthUser?> _signInOrCreateAccount(
    BuildContext context,
    String endpoint,
    String email,
    String password, {
    void Function(String)? onError,
    bool showErrorSnackbar = true,
  }) async {
    try {
      final json = await authCall(() => _api.request('POST', endpoint,
          body: {'email': email.trim(), 'password': password},
          authenticated: false)) as Map<String, dynamic>;
      final session = ApiSession.fromAuthResponse(json);
      await _api.setSession(session);
      final user = MelodioApiUser(session);
      currentUser = user;
      await maybeCreateUser(user);
      return user;
    } on FirebaseAuthException catch (e) {
      final errorMsg = switch (e.code) {
        'email-already-in-use' => 'Error: The email is already in use by a different account',
        'invalid-credential' =>
          'Error: The supplied auth credential is incorrect, malformed or has expired',
        _ => 'Error: ${e.message}',
      };
      if (context.mounted) _showError(context, errorMsg, onError, showErrorSnackbar);
      return null;
    }
  }
}
