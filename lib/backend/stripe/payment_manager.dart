import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/number_symbols_data.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '../../flutter_flow/flutter_flow_util.dart';

import '../../flutter_flow/flutter_flow_widgets.dart';
import '../cloud_functions/cloud_functions.dart';

/// Live payments only in builds made with --dart-define=STRIPE_LIVE=true
/// (the server's STRIPE_MODE must match).
const _isProd = bool.fromEnvironment('STRIPE_LIVE');

// Stripe Credentials
const _kProdStripePublishableKey =
    'pk_live_51SE7xtAwx7NUwb6gV6411gwb92xTYy3tfsaxXVtT6CJLnMMrXQOqQwBqB6JPk41Gwn06hB5HQ42cOhoDTikn3yl900slEdHIFB';
const _kTestStripePublishableKey =
    'pk_test_51SE7y2PfVVcw3CgCCkeTOWguOFsyo4VZcntW3xulEqMrt0v0ZTo8UpB9fyt6VJK0SeRwomxWTTQiI0D4yX7aKIsl00YlxDrNd1';
const _kAppleMerchantId = '';

String stripePublishableKey() =>
    _isProd ? _kProdStripePublishableKey : _kTestStripePublishableKey;
String merchantIdentifier() => isAndroid ? '' : _kAppleMerchantId;

Future initializeStripe() async {
  Stripe.publishableKey = stripePublishableKey();
  if (merchantIdentifier().isNotEmpty) {
    Stripe.merchantIdentifier = merchantIdentifier();
  }
  await Stripe.instance.applySettings();
}

class StripePaymentResponse {
  const StripePaymentResponse({this.paymentId, this.errorMessage, this.applied = false});
  final String? paymentId;
  final String? errorMessage;

  /// True once the server confirmed the payment with Stripe and applied it.
  final bool applied;
}

/// Asks the server to check the payment with Stripe and apply it.
Future<StripePaymentResponse> _confirmOnServer(String paymentId) async {
  final r = await makeCloudCall('stripeConfirm', {'paymentId': paymentId});
  if (r['applied'] == true) {
    return StripePaymentResponse(paymentId: paymentId, applied: true);
  }
  return StripePaymentResponse(
    paymentId: paymentId,
    errorMessage: 'O pagamento ainda não foi confirmado. Tenta novamente daqui a pouco.',
  );
}

/// Pays for [product] ('post_basic', 'post_premium' or 'proposal') of [target].
/// The server sets the price; [amount] (in cents) is only shown on the web form.
Future<StripePaymentResponse> processStripePayment(
  BuildContext context, {
  required String product,
  required DocumentReference target,
  required num amount,
  String currency = 'EUR',
  String description = '',
  bool allowGooglePay = false,
  bool allowApplePay = false,
  ThemeMode themeStyle = ThemeMode.system,
  Color? buttonColor,
  Color? buttonTextColor,
}) async {
  try {
    final response = await makeCloudCall(
      'stripePaymentSheet',
      {'product': product, 'target': target.path},
    );
    final success = response['success'] ?? false;
    if (!success || !response.containsKey('paymentId')) {
      return StripePaymentResponse(
          errorMessage: response['error'] ?? 'Não foi possível iniciar o pagamento.');
    }
    amount = (response['amount'] as num?) ?? amount;

    /// For web, display a payment sheet with a credit card form.
    if (kIsWeb) {
      return showWebPaymentSheet(
        context,
        paymentId: response['paymentId'],
        paymentIntentSecret: response['paymentIntent'],
        amount: amount,
        currency: currency,
        description: description,
        buttonColor: buttonColor,
        buttonTextColor: buttonTextColor,
        themeStyle: themeStyle,
      );
    }

    /// For mobile, use the native Stripe payment sheet to pay.
    ///
    /// First, initialize payment using the Stripe payment sheet.
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: response['paymentIntent'],
        customerEphemeralKeySecret: response['ephemeralKey'],
        customerId: response['customer'],
        merchantDisplayName: 'Melodio',
        googlePay: allowGooglePay
            ? PaymentSheetGooglePay(
                merchantCountryCode: 'PT',
                currencyCode: currency,
                testEnv: !_isProd,
              )
            : null,
        applePay: isiOS && allowApplePay
            ? PaymentSheetApplePay(
                merchantCountryCode: 'PT',
              )
            : null,
        style: themeStyle,
        appearance: PaymentSheetAppearance(
          primaryButton: PaymentSheetPrimaryButtonAppearance(
            colors: PaymentSheetPrimaryButtonTheme(
              light: PaymentSheetPrimaryButtonThemeColors(
                background: buttonColor,
                text: buttonTextColor,
              ),
              dark: PaymentSheetPrimaryButtonThemeColors(
                background: buttonColor,
                text: buttonTextColor,
              ),
            ),
          ),
        ),
      ),
    );

    /// Then show the payment sheet and confirm payment.
    await Stripe.instance.presentPaymentSheet();

    /// Finally, let the server verify the payment and apply it.
    return _confirmOnServer(response['paymentId'] as String);
  } catch (e) {
    if (e is StripeException && e.error.code == FailureCode.Canceled) {
      return StripePaymentResponse();
    }
    return StripePaymentResponse(errorMessage: '$e');
  }
}

Future<StripePaymentResponse> showWebPaymentSheet(
  BuildContext context, {
  required String paymentId,
  required String paymentIntentSecret,
  required num amount,
  required String currency,
  required String description,
  Color? buttonColor,
  Color? buttonTextColor,
  ThemeMode? themeStyle,
}) async {
  final isDarkMode = themeStyle == null
      ? Theme.of(context).brightness == Brightness.dark
      : themeStyle == ThemeMode.dark;
  buttonColor = buttonColor ?? FlutterFlowTheme.of(context).primary;
  final screenWidth = MediaQuery.sizeOf(context).width;

  Column buildPaymentSheet(BuildContext context, double width) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: width,
                padding: const EdgeInsets.fromLTRB(24.0, 14.0, 24.0, 24.0),
                color: isDarkMode ? Color(0xFF101213) : Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Pagamento',
                                style: GoogleFonts.outfit(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Color(0xFF101213),
                                  fontSize: 28,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 22,
                                  color: isDarkMode
                                      ? Color(0xFF95A1AC)
                                      : Color(0xFF57636C),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 8.0),
                          Text(
                            description,
                            style: GoogleFonts.outfit(
                              color: isDarkMode
                                  ? Color(0xFF95A1AC)
                                  : Color(0xFF57636C),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    CardField(
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: buttonColor!,
                            width: 2.0,
                          ),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: isDarkMode
                                ? Color(0xFF22282F)
                                : Color(0xFFE0E3E7),
                            width: 2.0,
                          ),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        fillColor: Color(0xFFF1F4F8),
                        filled: isDarkMode,
                      ),
                      style: GoogleFonts.outfit(
                        color: isDarkMode ? Colors.white : Color(0xFF101213),
                        fontSize: 14,
                      ),
                      // enablePostalCode: true,
                    ),
                    const SizedBox(height: 20.0),
                    FFButtonWidget(
                      onPressed: () async {
                        try {
                          final response = await Stripe.instance.confirmPayment(
                            paymentIntentClientSecret: paymentIntentSecret,
                            data: PaymentMethodParams.card(
                              paymentMethodData: PaymentMethodData(),
                            ),
                            options: PaymentMethodOptions(),
                          );
                          if (response.status ==
                              PaymentIntentsStatus.Succeeded) {
                            final confirmed = await _confirmOnServer(paymentId);
                            if (context.mounted) Navigator.pop(context, confirmed);
                          }
                        } catch (e) {
                          // Only one pop: popping twice also closed the page behind.
                          final canceled = e is StripeException &&
                              e.error.code == FailureCode.Canceled;
                          if (context.mounted) {
                            Navigator.pop(
                              context,
                              canceled
                                  ? StripePaymentResponse()
                                  : StripePaymentResponse(errorMessage: '$e'),
                            );
                          }
                        }
                      },
                      text:
                          'Pagar ${_displayAmount(currency, amount.toDouble())}',
                      options: FFButtonOptions(
                        width: double.infinity,
                        height: 44,
                        color: buttonColor,
                        textStyle: GoogleFonts.outfit(
                          color: buttonTextColor ?? Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        elevation: 2,
                        borderSide: BorderSide(
                          color: Colors.transparent,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );

  final response = await showDialog<StripePaymentResponse>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: buildPaymentSheet(context, min(420, screenWidth - 16)),
    ),
  );
  // Return the payment response, or an empty response if the user canceled.
  return response ?? StripePaymentResponse();
}

String _displayAmount(String currency, double amount) {
  final digitFractions = currencyFractionDigits[currency.toUpperCase()] ?? 2;
  amount /= pow(10, digitFractions);
  return NumberFormat.simpleCurrency(name: currency).format(amount);
}
