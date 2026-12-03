import 'package:flutter/material.dart';

import '/auth/api_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/stripe/payment_manager.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_widgets.dart';

/// What can be done with a proposal in the chat:
///  - the person who received it can accept it;
///  - once accepted, the person who made it pays it (price checked by the server);
///  - after a verified payment it shows as paid.
class ProposalActions extends StatefulWidget {
  const ProposalActions({super.key, required this.message});

  final ChatMessagesRecord message;

  @override
  State<ProposalActions> createState() => _ProposalActionsState();
}

class _ProposalActionsState extends State<ProposalActions> {
  bool _busy = false;

  String get _price {
    final p = widget.message.proposal.suggestedPrice;
    return p == p.roundToDouble() ? p.toStringAsFixed(0) : p.toStringAsFixed(2);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível concluir a ação. Tenta novamente.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _accept() => _run(() async {
        await widget.message.reference.update({'proposal.artist_agree': true});
      });

  Future<void> _pay() => _run(() async {
        final result = await processStripePayment(
          context,
          product: 'proposal',
          target: widget.message.reference,
          amount: (widget.message.proposal.suggestedPrice * 100).round(),
          description: 'Proposta: ${widget.message.proposal.suggestedTitle}',
          allowGooglePay: true,
          buttonColor: FlutterFlowTheme.of(context).primary,
          buttonTextColor: FlutterFlowTheme.of(context).primaryBackground,
        );
        if (!mounted) return;
        if (result.applied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pagamento concluído.')),
          );
        } else if (result.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.errorMessage!)),
          );
        }
      });

  Widget _status(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          text,
          style: FlutterFlowTheme.of(context).bodyMedium.override(
                fontFamily: 'Poppins',
                // The proposal card is dark, so the default text colour vanished.
                color: Colors.white,
                letterSpacing: 0.0,
                fontStyle: FontStyle.italic,
              ),
        ),
      );

  Widget _button(String text, VoidCallback onPressed) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: FFButtonWidget(
          onPressed: _busy ? null : onPressed,
          text: text,
          showLoadingIndicator: true,
          options: FFButtonOptions(
            height: 40.0,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
            // primary is the card's own colour; tertiary stands out on it.
            color: FlutterFlowTheme.of(context).tertiary,
            textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  letterSpacing: 0.0,
                ),
            elevation: 0.0,
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final proposal = widget.message.proposal;
    if (!proposal.hasSuggestedPrice()) return const SizedBox.shrink();
    final mine = widget.message.user == currentUserReference;

    if (proposal.paid) return _status('Proposta paga ✓');
    if (!proposal.artistAgree) {
      return mine
          ? _status('À espera de resposta')
          : _button('Aceitar proposta', _accept);
    }
    return mine
        ? _button('Pagar $_price €', _pay)
        : _status('Proposta aceite. À espera do pagamento.');
  }
}
