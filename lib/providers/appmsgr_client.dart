import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

const _worldChannelKey = 'appmsgr_world_channel_id';

final appMsgrClientProvider = Provider<AppMsgrClient>((ref) {
  return AppMsgrClient.withApiKey(
    apiKey: AppMsgrDemoConfig.apiKey,
    baseUrl: AppMsgrDemoConfig.baseUrl,
  );
});

/// Returns the world channel ID, creating it on first run.
final worldChannelIdProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(_worldChannelKey);
  if (cached != null && cached.isNotEmpty) return cached;

  final client = ref.read(appMsgrClientProvider);
  final channel = await client.channels.createChannel(
    tenantId: AppMsgrDemoConfig.tenantId,
    name: 'World',
    type: 'world',
    scope: 'global',
  );
  await prefs.setString(_worldChannelKey, channel.id);
  return channel.id;
});
