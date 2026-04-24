# AppMsgr Flutter Demo — Quickstart

> Experienced with Flutter? You're 5 minutes from a running demo.

## 1. Prerequisites

- Flutter 3.10+ (`flutter doctor`)
- AppMsgr API key and Tenant ID — [free signup at appmsgr.com](https://appmsgr.com)

## 2. Clone

```bash
git clone https://github.com/appmsgr/flutter-demo.git
cd flutter-demo
flutter pub get
```

## 3. Run

**VS Code:** Open `.vscode/launch.json`, replace the two `REPLACE_ME` placeholders, hit F5.

**Terminal:**

```bash
./scripts/run_demo.sh
# — prompts for API key and Tenant ID on first run, saves to .env.local
```

**Manual:**

```bash
flutter run \
  --dart-define=APPMSGR_API_KEY=appmsgr_live_xxx \
  --dart-define=APPMSGR_TENANT_ID=your-tenant-uuid
```

## 4. What to try

| Tab | Action |
|-----|--------|
| Chat | Type a message, send it. Open a second simulator and watch it arrive in real-time. Long-press any message to react. Tap "Translate" on a message. |
| Mail | Tap the ✉ icon to send yourself a demo mail. Tap a mail item to mark it read. |
| Push | Tap "Register for push notifications". Requires FCM setup on the server (see § Push below). |

## § Push notifications setup

1. Create a Firebase project and enable Cloud Messaging.
2. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) into the app.
3. On your AppMsgr server, set FCM credentials:

```bash
curl -X POST https://api.appmsgr.com/api/v1/notifications/push-config \
  -H "X-API-Key: appmsgr_live_xxx" \
  -H "Content-Type: application/json" \
  -d '{"platform":"fcm","projectId":"your-firebase-project","serviceAccountJson":"..."}'
```

## Going to production

Replace the API key client with a JWT-based client:

```dart
// Your backend mints the JWT:
// POST /auth/user-token  { Authorization: "X-API-Key: appmsgr_live_xxx", playerId, playerUsername }

final client = AppMsgrClient.withUserToken(userToken: jwtFromYourBackend);
```

Never ship the API key in client code.
