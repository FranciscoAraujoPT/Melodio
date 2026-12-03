import '/backend/api/api_client.dart';

/// Auth error with Firebase-style codes, so existing error handling keeps working.
class FirebaseAuthException implements Exception {
  FirebaseAuthException({required this.code, this.message});

  /// Server errors arrive in English with a code: show them in Portuguese.
  factory FirebaseAuthException.fromApi(ApiException e) {
    final code = switch (e.code) {
      'already-exists' => 'email-already-in-use',
      'unauthenticated' || 'invalid-token' => 'requires-recent-login',
      _ => e.code,
    };
    final message = switch (code) {
      'email-already-in-use' => 'Este email já está registado.',
      'invalid-credential' => 'Email ou password incorretos.',
      'too-many-requests' => 'Demasiadas tentativas. Tenta novamente daqui a um minuto.',
      'user-disabled' => 'Esta conta foi desativada.',
      'requires-recent-login' => 'A sessão expirou. Entra novamente.',
      _ when e.message.contains('badly formatted') => 'O email não é válido.',
      _ when e.message.contains('at least 6') => 'A password tem de ter pelo menos 6 caracteres.',
      _ when e.message.contains('reset link') => 'O link expirou. Pede um novo.',
      _ => 'Não foi possível concluir o pedido. Tenta novamente.',
    };
    return FirebaseAuthException(code: code, message: message);
  }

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
      message: 'Não foi possível contactar o servidor. Verifica a ligação.',
    );
  }
}
