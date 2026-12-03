import 'package:flutter/material.dart';

import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/discover/discover/discover_widget.dart';

String _normalize(String s) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
  const to = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
  final b = StringBuffer();
  for (final r in s.trim().runes) {
    final c = String.fromCharCode(r);
    final i = from.indexOf(c);
    b.write(i >= 0 ? to[i] : c);
  }
  return b.toString().toLowerCase();
}

/// Home search: opens Discover filtered by the instrument or style typed
/// (accents and case don't matter). It used to do nothing.
Future<void> searchFromHome(BuildContext context, String text) async {
  final q = _normalize(text);
  if (q.isEmpty) return;
  final instruments = await queryInstrumentsRecordOnce();
  final styles = await queryMusicStylesRecordOnce();
  bool matches(String name) => _normalize(name).contains(q) || q.contains(_normalize(name));

  final i = instruments.where((e) => matches(e.name)).map((e) => e.reference).toList();
  final st = styles.where((e) => matches(e.name)).map((e) => e.reference).toList();
  if (!context.mounted) return;
  if (i.isEmpty && st.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Não encontrámos instrumentos ou estilos com "$text".')),
    );
    return;
  }
  context.pushNamed(
    DiscoverWidget.routeName,
    queryParameters: {
      'entryFilters': serializeParam(
        FeedFiltersStruct(instruments: i, styles: st),
        ParamType.DataStruct,
      ),
    }.withoutNulls,
  );
}
