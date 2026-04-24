import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config.dart';
import '../../providers/appmsgr_client.dart';

/// The demo uses tenantId as the playerId for simplicity.
/// In production, use the authenticated player's own ID.
const _demoPlayerId = 'demo-player';

final mailInboxProvider = FutureProvider<List<Mail>>((ref) async {
  final client = ref.read(appMsgrClientProvider);
  final page = await client.mail.getInbox(
    tenantId: AppMsgrDemoConfig.tenantId,
    playerId: _demoPlayerId,
  );
  return page.mail;
});

final unreadCountProvider = FutureProvider<int>((ref) async {
  final client = ref.read(appMsgrClientProvider);
  return client.mail.getUnreadCount(
    tenantId: AppMsgrDemoConfig.tenantId,
    playerId: _demoPlayerId,
  );
});
