import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyAMpVykc7HEWGk_MsNtJ3PNmhDkmcCT-tI",
            authDomain: "melodio-102sjt.firebaseapp.com",
            projectId: "melodio-102sjt",
            storageBucket: "melodio-102sjt.firebasestorage.app",
            messagingSenderId: "824520043731",
            appId: "1:824520043731:web:4331d0f248ddf3fe837826",
            measurementId: "G-FFEBEM1Z6G"));
  } else {
    await Firebase.initializeApp();
  }
}
