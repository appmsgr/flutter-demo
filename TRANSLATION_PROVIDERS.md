# Translation Providers

AppMsgr's translation layer sits between your Flutter app and a translation API.
Your Flutter code always calls the same AppMsgr endpoint regardless of which
provider powers it on the server side.

```dart
// Flutter — unchanged regardless of server-side provider
await client.translations.translate(messageId: id, targetLanguage: 'ko');
```

The provider is configured on the **AppMsgr server**, not in the client.

---

## Google Cloud Translate (default, production-ready)

AppMsgr ships with GCP support. Cost: ~$20/1M chars, but AppMsgr's per-language
cache reduces effective cost by ~99% (translate once, serve cached result to all viewers).

### Setup

1. In [Google Cloud Console](https://console.cloud.google.com), enable **Cloud Translation API**.
2. Create a service account with the `Cloud Translation API User` role.
3. Download the JSON key file.
4. Set the credentials on your AppMsgr server:

```bash
# Kubernetes secret
kubectl create secret generic appmsgr-gcp \
  --from-file=key.json=./service-account-key.json \
  -n appmsgr

# Or as an env var for local/Docker:
export GOOGLE_TRANSLATE_API_KEY=AIza...
```

5. Supported languages: [cloud.google.com/translate/docs/languages](https://cloud.google.com/translate/docs/languages)

---

## AWS Translate

AppMsgr does not natively support AWS Translate yet.

**Workaround option A — thin proxy:** Deploy a small Lambda/API Gateway that accepts
AppMsgr's translation request shape and forwards it to `translate.{region}.amazonaws.com`.
Point AppMsgr's translation base URL at your proxy.

**Workaround option B — AppMsgr fork:** Replace `api/src/translation/google-translate.service.ts`
with an AWS Translate client using the AWS SDK v3 `@aws-sdk/client-translate`.

Auth: SigV4 signed. Cost: $15/1M chars (first 2M/month free tier).

---

## Azure Translator

REST-compatible with a simple subscription key header — closest drop-in to GCP.

**To integrate:** swap the GCP client in `api/src/translation/` for an `axios` call:

```typescript
// POST https://api.cognitive.microsofttranslator.com/translate?api-version=3.0&to=ko
// Headers: Ocp-Apim-Subscription-Key, Ocp-Apim-Subscription-Region
```

Cost: $10/1M chars (first 2M/month free). Regional endpoints available for data residency.

---

## Alibaba Cloud Machine Translation

Strong for CJK (Chinese, Japanese, Korean) and may offer cost advantages for
apps targeting Asian markets.

**API shape:** HMAC-SHA1 signed REST.
**Endpoint:** `https://mt.aliyuncs.com/`
**Docs:** [alibabacloud.com/help/machine-translation](https://www.alibabacloud.com/help/machine-translation)

Integration requires updating `api/src/translation/` to use the Alibaba Cloud SDK
or a signed HTTP client. No SDK-level changes on the Flutter side.

---

## Auto-pause behavior (all providers)

After 3 minutes of channel inactivity, AppMsgr pauses auto-translation to save API costs.
A "Translate" button appears in the client — tapping it resumes translation for that message.
This behavior is server-side and works identically regardless of provider.
