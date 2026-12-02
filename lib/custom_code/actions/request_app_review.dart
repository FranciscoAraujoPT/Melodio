// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
//
import 'package:in_app_review/in_app_review.dart';

Future<void> requestAppReview() async {
  final InAppReview inAppReview = InAppReview.instance;

  if (await inAppReview.isAvailable()) {
    // Native in-app review available
    await inAppReview.requestReview();
  } else {
    // Fallback: open the app store page directly
    // Replace with your app IDs
    const String appStoreId = 'YOUR_IOS_APPSTORE_ID';
    const String playStoreId = 'com.yourcompany.yourapp';

    await inAppReview.openStoreListing(
      appStoreId: appStoreId,
      microsoftStoreId: null,
    );
  }
}
