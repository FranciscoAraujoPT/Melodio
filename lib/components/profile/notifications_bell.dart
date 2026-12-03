import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';

import '/auth/api_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/chat/chat_main/chat_main_widget.dart';

/// Bell with the number of conversations that have unread messages.
/// Tapping it opens Mensagens. (It used to always show "1" and do nothing.)
class NotificationsBell extends StatelessWidget {
  const NotificationsBell({super.key});

  bool _unread(ChatsRecord chat) {
    final me = currentUserReference;
    return chat.activeUsers.contains(me) &&
        chat.lastMessage.isNotEmpty &&
        chat.lastMessageSentBy != me &&
        !chat.lastMessageSeenBy.contains(me);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<ChatsRecord>>(
        stream: queryChatsRecord(
          queryBuilder: (q) => q.where('users', arrayContains: currentUserReference),
        ),
        builder: (context, snapshot) {
          final count = (snapshot.data ?? []).where(_unread).length;
          return InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => context.pushNamed(ChatMainWidget.routeName),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: badges.Badge(
                showBadge: count > 0,
                badgeContent: Text(
                  count > 9 ? '9+' : '$count',
                  style: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 10.0,
                        letterSpacing: 0.0,
                      ),
                ),
                badgeColor: FlutterFlowTheme.of(context).primary,
                elevation: 0.0,
                shape: badges.BadgeShape.circle,
                position: badges.BadgePosition.topEnd(),
                animationType: badges.BadgeAnimationType.scale,
                child: Icon(
                  Icons.notifications_none,
                  color: FlutterFlowTheme.of(context).primary,
                  size: 28.0,
                ),
              ),
            ),
          );
        },
      );
}
