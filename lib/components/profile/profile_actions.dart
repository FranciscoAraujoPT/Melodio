import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '/app_config.dart';
import '/auth/api_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Copies a link to the profile and tells the user.
Future<void> shareProfile(BuildContext context, DocumentReference userRef) async {
  final link = '$appUrl/profile?userRef=${Uri.encodeComponent(userRef.id)}';
  await Clipboard.setData(ClipboardData(text: link));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link do perfil copiado.')),
    );
  }
}

/// Opens an email to support to report a profile.
Future<void> reportUser(BuildContext context, DocumentReference userRef) async {
  final uri = Uri(
    scheme: 'mailto',
    path: supportEmail,
    query: Uri(queryParameters: {
      'subject': 'Denúncia do utilizador ${userRef.id}',
      'body': 'Quero reportar o utilizador ${userRef.id}.\n\n'
          'Motivo:\n\n\n'
          '(Enviado por $currentUserUid)',
    }).query,
  );
  final opened = await launchUrl(uri);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o email. Escreve-nos para $supportEmail.')),
    );
  }
}
