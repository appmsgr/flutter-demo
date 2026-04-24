import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/appmsgr_client.dart';

enum RegistrationState { idle, registering, registered, error }

class NotificationNotifier extends AsyncNotifier<RegistrationState> {
  @override
  Future<RegistrationState> build() async => RegistrationState.idle;

  Future<void> register() async {
    state = const AsyncValue.data(RegistrationState.registering);
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token == null) throw Exception('Could not obtain FCM token');

      final client = ref.read(appMsgrClientProvider);
      await client.notifications.registerDevice(
        platform: 'fcm',
        token: token,
      );
      state = const AsyncValue.data(RegistrationState.registered);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final notificationProvider =
    AsyncNotifierProvider<NotificationNotifier, RegistrationState>(NotificationNotifier.new);
