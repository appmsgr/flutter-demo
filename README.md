# AppMsgr Flutter Demo

A self-contained Flutter app that demonstrates all four AppMsgr pillars in a single
tabbed UI — ready to customize and ship as the foundation of your real app.

> **In a hurry?** See [QUICKSTART.md](QUICKSTART.md).

---

## What you'll build

| Tab | What you'll see |
|-----|-----------------|
| **Chat** | World chat channel with real-time message delivery, emoji reactions, and one-tap translation |
| **Mail** | Persistent in-app inbox with unread badge, mark-as-read, and a send-demo-mail action |
| **Push** | Device registration for FCM/APNs push notifications with a configuration walkthrough |

---

## Prerequisites

- [Flutter](https://flutter.dev/docs/get-started/install) 3.10+ (`flutter doctor`)
- An AppMsgr account — [free signup at appmsgr.com](https://appmsgr.com)
- Your **API key** (`appmsgr_live_...`) and **Tenant ID** (UUID) from the dashboard

---

## Step 0 — Clone & configure

```bash
git clone https://github.com/appmsgr/flutter-demo.git
cd flutter-demo
flutter pub get
```

**VS Code:** Open `.vscode/launch.json` and replace the two `REPLACE_ME` values with your
API key and Tenant ID, then press **F5** to launch.

**Claude Code / Cursor:** The `.cursorrules` and `CLAUDE.md` files give your AI assistant
full context about the project. Just open the repo and start asking questions or making changes.

**Terminal:**

```bash
./scripts/run_demo.sh
# Prompts for your API key and Tenant ID on first run, saves to .env.local
```

---

## Step 1 — Real-time chat (5 min)

Run the app and go to the **Chat** tab. A World channel is automatically created on first launch.

**Try it:**
- Type a message and tap Send
- Open a second simulator (`flutter run -d <device-id>`) and watch the message arrive in real-time
- Long-press any message to react with an emoji
- Tap **Translate** on any message (see Step 3)

**How it works:**

```dart
// lib/features/chat/chat_provider.dart

// History (REST)
final page = await client.messages.getMessages(channelId: id, limit: 50);

// Real-time (GraphQL WebSocket subscription)
final stream = client.graphql.subscribeToMessages(channelId);
// stream emits Map<String, dynamic> — parse with Message.fromJson(data['messageCreated'])

// Send
await client.messages.sendMessage(channelId: id, content: text);

// React
await client.reactions.addReaction(messageId: id, emoji: '👍');
```

The channel is auto-created by `worldChannelIdProvider` in `lib/providers/appmsgr_client.dart`
and the ID is persisted to SharedPreferences so subsequent launches reuse it.

---

## Step 2 — Mail inbox (5 min)

Go to the **Mail** tab. Tap the ✉ icon in the top-right to send yourself a demo mail.
Tap the mail item to mark it read — the unread badge on the tab updates.

**How it works:**

```dart
// lib/features/mail/mail_provider.dart

final inbox = await client.mail.getInbox(tenantId: t, playerId: p);
final unread = await client.mail.getUnreadCount(tenantId: t, playerId: p);
await client.mail.markAsRead(mailId: id);

// Send (typically from your game backend, works from client in demo mode)
await client.mail.sendMail(
  tenantId: t, recipientType: 'player', recipientId: playerId,
  subject: 'Welcome!', body: 'Hello from AppMsgr.', type: 'system',
);
```

Mail is **persistent** — it stays in the inbox until explicitly deleted. Use it for
battle reports, resource-ready alerts, system announcements, and P2P gifts.

---

## Step 3 — Translations (2 min)

Translations are inline in the Chat tab. Tap **Translate** on any message — the text is
replaced with the translation in your device locale language. Tap **↩ Original** to switch back.

**How it works:**

```dart
// lib/features/chat/widgets/message_bubble.dart

final result = await client.translations.translate(
  messageId: message.id,
  targetLanguage: Localizations.localeOf(context).languageCode,
);
```

AppMsgr caches translations per (messageId, language) — the first call hits the provider,
subsequent viewers get the cached result instantly.

See [TRANSLATION_PROVIDERS.md](TRANSLATION_PROVIDERS.md) for GCP setup and AWS/Azure/Alibaba alternatives.

---

## Step 4 — Push notifications (10 min)

Go to the **Push** tab and tap **Register for push notifications**.

Before notifications can be delivered, you need to:

1. Add Firebase to this app ([flutterfire setup](https://firebase.flutter.dev/docs/overview))
2. Place `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the project
3. Configure FCM on your AppMsgr server:

```bash
curl -X POST https://api.appmsgr.com/api/v1/notifications/push-config \
  -H "X-API-Key: appmsgr_live_xxx" \
  -H "Content-Type: application/json" \
  -d '{
    "platform": "fcm",
    "projectId": "your-firebase-project-id",
    "serviceAccountJson": "<paste JSON key>"
  }'
```

AppMsgr then pushes for: new DMs, mail received, channel mentions, and system announcements.

---

## Going to production

### Replace API key auth with JWT

Never ship the API key in Flutter. Use this flow instead:

1. Flutter authenticates with your backend
2. Backend calls AppMsgr `POST /auth/user-token`
3. AppMsgr returns a short-lived JWT
4. Flutter initializes the SDK with the JWT:

```dart
final jwt = await myBackend.getAppMsgrToken(userId: currentUser.id);
final client = AppMsgrClient.withUserToken(userToken: jwt);
```

### Add more channel types

Change `type` in `worldChannelIdProvider` — try `'dm'`, `'alliance'`, `'officer'`, `'party'`.

### Custom message types

```dart
await client.messages.sendMessage(
  channelId: id,
  content: 'Alliance rally!',
  type: 'coordinates',
  metadata: {'x': 142, 'y': 88, 'mapId': 'world'},
);
// Render by switching on message.type in message_bubble.dart
```

---

## Project structure

```
lib/
  main.dart                     Entry point, reads --dart-define env vars
  app.dart                      go_router shell + bottom navigation
  config.dart                   APPMSGR_API_KEY / APPMSGR_TENANT_ID / APPMSGR_BASE_URL
  providers/appmsgr_client.dart SDK singleton + auto world-channel bootstrap
  features/
    chat/                       Step 1 — real-time chat
    mail/                       Step 2 — persistent mail inbox
    notifications/              Step 4 — FCM/APNs device registration
    setup/                      Shown when env vars not set
  shared/widgets/               Reusable UI components
scripts/
  run_demo.sh                   Interactive launcher (saves .env.local)
  create_world_channel.sh       curl helper to manually create a channel
.vscode/
  launch.json                   VS Code run configs with dart-define
  extensions.json               Recommended extensions
CLAUDE.md / .cursorrules        AI assistant context for Claude Code and Cursor
QUICKSTART.md                   5-minute cheat sheet
TRANSLATION_PROVIDERS.md        GCP + AWS + Azure + Alibaba setup notes
```

---

## License

MIT
