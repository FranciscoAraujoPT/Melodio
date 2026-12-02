import '/backend/api/api_client.dart';

/// Server-side calls that used to be Firebase Cloud Functions, now endpoints
/// of the Melodio API:
///   Stripe                  -> POST /v1/stripe/call
///   initStripePayment       -> POST /v1/stripe/payment-sheet (live keys)
///   initStripeTestPayment   -> POST /v1/stripe/payment-sheet (test keys)
///
/// A failed call returns the error body when there is one (e.g.
/// {success: false, error: ...}) or an empty map, unless [throwErrors] is set.
Future<Map<String, dynamic>> makeCloudCall(
  String callName,
  Map<String, dynamic> input, {
  Duration? timeout,
  bool throwErrors = false,
}) async {
  final (String path, Map<String, dynamic> body) = switch (callName) {
    'Stripe' => ('/v1/stripe/call', input),
    'initStripePayment' => ('/v1/stripe/payment-sheet', {...input, 'live': true}),
    'initStripeTestPayment' => ('/v1/stripe/payment-sheet', {...input, 'live': false}),
    _ => throw ArgumentError('Unknown server call "$callName"'),
  };
  try {
    final response = await ApiClient.instance
        .request('POST', path, body: body)
        .timeout(timeout ?? const Duration(seconds: 70));
    return response is Map ? Map<String, dynamic>.from(response) : {};
  } on ApiException catch (e) {
    print('Server call error! $callName\nCode: ${e.code}\nMessage: ${e.message}');
    if (throwErrors) rethrow;
    if (e.body is Map) {
      final body = Map<String, dynamic>.from(e.body as Map);
      if (body.containsKey('success')) return body;
      return {'success': false, 'error': e.message};
    }
  } catch (e) {
    print('Server call error: $callName $e');
    if (throwErrors) rethrow;
  }
  return {};
}
