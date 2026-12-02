import '/backend/api/api_client.dart';

/// Auth error with Firebase-style codes, so existing error handling keeps working.
class FirebaseAuthException implements Exception {
  FirebaseAuthException({required this.code, this.message});

  factory FirebaseAuthException.fromApi(ApiException e) => FirebaseAuthException(
        code: switch (e.code) {
          'already-exists' => 'email-already-in-use',
          'invalid-credential' => 'invalid-credential',
          'unauthenticated' || 'invalid-token' => 'requires-recent-login',
          _ => e.code,
        },
        message: e.message,
      );

  final String code;
  final String? message;

  @override
  String toString() => 'FirebaseAuthException($code): $message';
}

/// Runs an API call and rethrows its errors as [FirebaseAuthException].
Future<T> authCall<T>(Future<T> Function() fn) async {
  try {
    return await fn();
  } on ApiException catch (e) {
    throw FirebaseAuthException.fromApi(e);
  } on FirebaseAuthException {
    rethrow;
  } catch (e) {
    throw FirebaseAuthException(
      code: 'network-request-failed',
      message: 'Could not reach the server. Check your connection.',
    );
  }
}
