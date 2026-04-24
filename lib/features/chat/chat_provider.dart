import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/appmsgr_client.dart';

/// Initial message history for a channel.
final messageHistoryProvider = FutureProvider.family<List<Message>, String>((ref, channelId) async {
  final client = ref.read(appMsgrClientProvider);
  final page = await client.messages.getMessages(channelId: channelId, limit: 50);
  return page.messages;
});

/// Real-time stream of new messages for a channel.
final messageStreamProvider = StreamProvider.family<Message, String>((ref, channelId) {
  final client = ref.read(appMsgrClientProvider);
  return client.graphql
      .subscribeToMessages(channelId)
      .map((data) => Message.fromJson(data['messageCreated'] as Map<String, dynamic>));
});

/// Reactions summary keyed by messageId.
final reactionsProvider = FutureProvider.family<List<Reaction>, String>((ref, messageId) async {
  final client = ref.read(appMsgrClientProvider);
  return client.reactions.getReactions(messageId: messageId);
});
