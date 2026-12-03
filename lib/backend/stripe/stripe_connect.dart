import 'package:flutter/material.dart';

import '/auth/api_auth/auth_util.dart';
import '/backend/api/api_client.dart';
import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Opens Stripe's onboarding so an artist can receive payments.
///
/// The server creates the artist's Stripe Connect account (once) and stores
/// its id; the app only opens the onboarding link Stripe returns.
Future<void> openStripeOnboarding(BuildContext context) async {
  Future<void> fail(String message) => showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pagamentos'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Ok'),
            ),
          ],
        ),
      );

  final account = await StripeGroup.accountCall.call(
    businessType: 'individual',
    type: 'express',
    country: 'PT',
    email: currentUserEmail,
  );
  final accountId = StripeGroup.accountCall.id(account.jsonBody ?? '');
  if (!account.succeeded || accountId == null) {
    if (context.mounted) {
      await fail('Não foi possível criar a tua conta de pagamentos. Tenta novamente mais tarde.');
    }
    return;
  }

  final link = await StripeGroup.createAccountLinkCall.call(
    account: accountId,
    type: 'account_onboarding',
    // Simple pages on the API server telling the user to go back to the app.
    refreshUrl: '$apiBaseUrl/stripe/refresh',
    returnUrl: '$apiBaseUrl/stripe/return',
  );
  final url = StripeGroup.createAccountLinkCall.url(link.jsonBody ?? '');
  if (!link.succeeded || url == null) {
    if (context.mounted) {
      await fail('Não foi possível abrir o registo de pagamentos. Tenta novamente mais tarde.');
    }
    return;
  }
  await launchURL(url);
}
