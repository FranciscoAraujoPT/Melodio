import 'package:flutter/material.dart';

import '/auth/api_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_widgets.dart';

/// Shows a user's ratings and, on someone else's profile, lets you rate them
/// (one rating per person; rating again replaces yours).
Future<void> showRatingsSheet(BuildContext context, DocumentReference userRef) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: RatingsSheet(userRef: userRef),
      ),
    );

class RatingsSheet extends StatefulWidget {
  const RatingsSheet({super.key, required this.userRef});

  final DocumentReference userRef;

  @override
  State<RatingsSheet> createState() => _RatingsSheetState();
}

class _RatingsSheetState extends State<RatingsSheet> {
  int _stars = 0;
  final _comment = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  bool get _isMe => widget.userRef == currentUserReference;

  Future<void> _send(UserRecord user) async {
    if (_stars == 0 || _sending) return;
    setState(() => _sending = true);
    try {
      final mine = user.ratings
          .where((r) => r.comments.authorRef == currentUserReference)
          .map((r) => mapToFirestore(r.toMap()))
          .toList();
      if (mine.isNotEmpty) {
        await widget.userRef.update({'ratings': FieldValue.arrayRemove(mine)});
      }
      await widget.userRef.update({
        'ratings': FieldValue.arrayUnion([
          {
            'avaliation': _stars,
            'comments': {
              'authorRef': currentUserReference,
              'commentString': _comment.text.trim(),
            },
          },
        ]),
      });
      _comment.clear();
      setState(() => _stars = 0);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Obrigado pela tua avaliação!')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível enviar a avaliação.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _stars5(int value, {ValueChanged<int>? onTap, double size = 18}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          final icon = Icon(
            i < value ? Icons.star_rounded : Icons.star_border_rounded,
            color: FlutterFlowTheme.of(context).tertiary,
            size: size,
          );
          return onTap == null
              ? icon
              : InkWell(onTap: () => onTap(i + 1), child: icon);
        }),
      );

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      decoration: BoxDecoration(
        color: theme.primaryBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: StreamBuilder<UserRecord>(
        stream: UserRecord.getDocument(widget.userRef),
        builder: (context, snapshot) {
          final user = snapshot.data;
          final ratings = user?.ratings ?? [];
          final average = ratings.isEmpty
              ? 0.0
              : ratings.map((r) => r.avaliation).reduce((a, b) => a + b) / ratings.length;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                onPressed: () => Navigator.pop(context),
              ),
              Text('Avaliações', style: theme.titleMedium.override(fontFamily: 'Poppins', letterSpacing: 0)),
              const SizedBox(height: 4),
              Text(
                ratings.isEmpty
                    ? 'Ainda sem avaliações.'
                    : '${average.toStringAsFixed(1)} de 5 · ${ratings.length} avaliações',
                style: theme.bodySmall.override(fontFamily: 'Poppins', letterSpacing: 0),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: ratings.length,
                  separatorBuilder: (_, __) => const Divider(height: 16),
                  itemBuilder: (context, i) {
                    final r = ratings[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          _stars5(r.avaliation),
                          const SizedBox(width: 8),
                          if (r.comments.authorRef != null)
                            FutureBuilder<UserRecord>(
                              future: UserRecord.getDocumentOnce(r.comments.authorRef!),
                              builder: (context, a) => Text(
                                a.data?.displayName ?? '',
                                style: theme.bodySmall.override(fontFamily: 'Poppins', letterSpacing: 0),
                              ),
                            ),
                        ]),
                        if (r.comments.commentString.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(r.comments.commentString),
                          ),
                      ],
                    );
                  },
                ),
              ),
              if (!_isMe && user != null) ...[
                const Divider(height: 24),
                Text('A tua avaliação', style: theme.bodyMedium.override(fontFamily: 'Poppins', letterSpacing: 0)),
                const SizedBox(height: 8),
                _stars5(_stars, onTap: (v) => setState(() => _stars = v), size: 32),
                const SizedBox(height: 8),
                TextField(
                  controller: _comment,
                  maxLength: 300,
                  decoration: const InputDecoration(hintText: 'Comentário (opcional)'),
                ),
                FFButtonWidget(
                  onPressed: _stars == 0 || _sending ? null : () => _send(user),
                  text: 'Enviar avaliação',
                  options: FFButtonOptions(
                    height: 44,
                    color: theme.tertiary,
                    textStyle: theme.titleSmall.override(fontFamily: 'Poppins', color: Colors.white, letterSpacing: 0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
