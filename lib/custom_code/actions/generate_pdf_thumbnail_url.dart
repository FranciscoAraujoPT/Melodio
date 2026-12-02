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

import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';

/// Converts the first page of a PDF (from Firebase URL) into a PNG thumbnail
/// and uploads it to Firebase Storage, returning the public download URL.
Future<String> generatePdfThumbnailUrl(String pdfUrl) async {
  try {
    // Step 1: Download the PDF file from the URL
    final response = await http.get(Uri.parse(pdfUrl));
    if (response.statusCode != 200) {
      throw Exception('Failed to download PDF');
    }

    // Step 2: Open the PDF document
    final pdfDoc = await PdfDocument.openData(response.bodyBytes);

    // Step 3: Open the first page (index 1 in pdfx, not 0)
    final page = await pdfDoc.getPage(1); // pdfx uses 1-based indexing

    // Step 4: Render the page to an image (increase resolution with higher width/height)
    final PdfPageImage? pageImage = await page.render(
      width: page.width * 2,
      height: page.height * 2,
    );

    await page.close(); // Always close the page to release memory

    if (pageImage == null) {
      throw Exception('Failed to render PDF page to image');
    }

    final Uint8List pngBytes = pageImage.bytes;

    // Step 5: Upload image to Firebase Storage
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
    final ref = FirebaseStorage.instance.ref().child('pdf_previews/$fileName');
    final uploadTask = ref.putData(pngBytes);
    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return downloadUrl;
  } catch (e) {
    throw Exception('PDF to image failed: $e');
  }
}

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
