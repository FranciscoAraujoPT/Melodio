import 'package:flutter/material.dart';

import '/backend/backend.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';

/// "Guitarra, Voz | Fado" for an artist, "Promotor" for someone who hires.
/// Replaces a subtitle that was hard-coded as "Voz | Jazz" on every profile.
class ProfileSubtitle extends StatelessWidget {
  const ProfileSubtitle({super.key, required this.user});

  final UserRecord user;

  Future<String> _load() async {
    if (user.type != UserType.Artist) return 'Promotor';
    final artist = await queryArtistRecordOnce(parent: user.reference, singleRecord: true)
        .then((l) => l.firstOrNull);
    if (artist == null) return 'Músico';
    Future<List<String>> names(List<DocumentReference> refs) async {
      final docs = await Future.wait(refs.take(3).map((r) => r.get()));
      return docs
          .where((d) => d.exists)
          .map((d) => ((d.data() as Map<String, dynamic>)['name'] as String?) ?? '')
          .where((n) => n.isNotEmpty)
          .toList();
    }

    final instruments = await names(artist.instruments);
    final styles = await names(artist.musicStyles);
    final parts = [
      if (instruments.isNotEmpty) instruments.join(', '),
      if (styles.isNotEmpty) styles.join(', '),
    ];
    return parts.isEmpty ? 'Músico' : parts.join(' | ');
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
        future: _load(),
        builder: (context, snapshot) => Text(
          snapshot.data ?? '',
          textAlign: TextAlign.center,
          style: FlutterFlowTheme.of(context).bodyMedium.override(
                fontFamily: 'Poppins',
                letterSpacing: 0.0,
              ),
        ),
      );
}
