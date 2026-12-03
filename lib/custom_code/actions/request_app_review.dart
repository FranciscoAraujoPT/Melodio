// Automatic FlutterFlow imports
// Imports other custom actions
// Imports custom functions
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
