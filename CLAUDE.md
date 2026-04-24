# AppMsgr Flutter Demo — AI Assistant Context

## What this repo is

A self-contained Flutter demo for [AppMsgr](https://appmsgr.com) — a multi-tenant messaging infrastructure for mobile apps and games. This demo covers four pillars:

| Tab | Feature | AppMsgr API area |
|-----|---------|------------------|
| Chat | Real-time messaging, reactions | Messages + GraphQL WS subscriptions |
| Mail | Persistent inbox with unread badge | Mail REST API |
| Push | FCM/APNs device registration | Notifications REST API |
| (inline) | Per-message translation | Translation REST API |

## Project structure

```
lib/
  main.dart                        Entry point — reads dart-define env vars
  app.dart                         go_router shell with bottom nav (Chat / Mail / Push)
  config.dart                      APPMSGR_API_KEY, APPMSGR_TENANT_ID, APPMSGR_BASE_URL
  providers/
    appmsgr_client.dart            AppMsgrClient singleton + worldChannelIdProvider
  features/
    chat/
      chat_screen.dart             Step 1 — real-time chat UI
      chat_provider.dart           messageHistoryProvider, messageStreamProvider
      widgets/message_bubble.dart  Bubble with inline Translate + long-press reactions
      widgets/typing_indicator.dart Animated dots
    mail/
      mail_screen.dart             Step 2 — inbox list, send-demo-mail action
      mail_provider.dart           mailInboxProvider, unreadCountProvider
      widgets/mail_tile.dart       Single mail row
    notifications/
      notification_screen.dart     Step 4 — FCM registration + status
      notification_provider.dart   NotificationNotifier (AsyncNotifier)
    setup/
      setup_screen.dart            Shown when API key not configured
  shared/
    widgets/error_view.dart        Generic error + retry widget
```

## SDK quick reference

```dart
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

// Init (demo — API key direct)
final client = AppMsgrClient.withApiKey(apiKey: 'appmsgr_live_xxx');

// PRODUCTION: mint JWT from your backend, then:
// final client = AppMsgrClient.withUserToken(userToken: jwtFromBackend);

// Chat
await client.messages.sendMessage(channelId: id, content: 'Hello');
final page = await client.messages.getMessages(channelId: id, limit: 50);
final stream = client.graphql.subscribeToMessages(channelId); // Stream<Map>

// Reactions
await client.reactions.addReaction(messageId: id, emoji: '👍');

// Translation
final result = await client.translations.translate(messageId: id, targetLanguage: 'ko');

// Mail
final inbox = await client.mail.getInbox(tenantId: t, playerId: p);
await client.mail.markAsRead(mailId: id);

// Push
await client.notifications.registerDevice(platform: 'fcm', token: fcmToken);
```

## Auth model

| Mode | Who holds it | Use case |
|------|-------------|----------|
| `withApiKey(apiKey:)` | Flutter client (demo only) | Quick demo / prototype |
| `withUserToken(userToken:)` | Flutter client, JWT from backend | Production |

Production flow: Flutter → your backend → `POST /auth/user-token` (with server API key) → JWT → Flutter SDK.

## Real-time

GraphQL WebSocket subscriptions (via `graphql_flutter`):
- `client.graphql.subscribeToMessages(channelId)` → `Stream<Map<String, dynamic>>`
- Parse: `Message.fromJson(data['messageCreated'])`

Socket.IO events (not yet wrapped in SDK — raw `socket_io_client` needed for typing indicators):
- emit `channel:join`, `typing:start`, `typing:stop`
- listen `message.new`, `user.typing.start`, `user.typing.stop`

## Key REST endpoints

```
POST /api/v1/tenants/:tenantId/channels          Create channel
POST /api/v1/channels/:channelId/messages        Send message
GET  /api/v1/channels/:channelId/messages        Paginated history
POST /api/v1/messages/:messageId/translate       Translate
POST /api/v1/tenants/:tenantId/mail              Send mail
GET  /api/v1/tenants/:tenantId/mail              Inbox
POST /api/v1/notifications/devices               Register device
```

Base URL: `https://api.appmsgr.com` (override with `APPMSGR_BASE_URL` dart-define)

## How to run

```bash
# With VS Code launch config — fill in .vscode/launch.json values, then F5

# Or from the terminal:
./scripts/run_demo.sh

# Or manually:
flutter run \
  --dart-define=APPMSGR_API_KEY=appmsgr_live_xxx \
  --dart-define=APPMSGR_TENANT_ID=your-tenant-uuid
```

## Extending the demo

- **New channel type**: change the `type` param in `worldChannelIdProvider` (e.g. `'dm'`, `'alliance'`)
- **Custom message types**: set `type: 'battle_report'` and put structured data in `metadata: {}`
- **Multiple channels**: add a channel-list screen and pass different channelIds to providers
- **Offline queue**: set `AppMsgrConfig(enableOfflineQueue: true)` in the client init
