/// AppMsgr demo configuration.
///
/// Values are injected at build time via --dart-define:
///   APPMSGR_API_KEY     — your AppMsgr API key (required)
///   APPMSGR_TENANT_ID   — your tenant UUID (required)
///   APPMSGR_BASE_URL    — override API base URL (optional, default: https://api.appmsgr.com)
///
/// PRODUCTION NOTE: In a real app, never ship the API key in client code.
/// Instead, have your game/app backend call POST /auth/user-token with the
/// server-side API key and return the short-lived JWT to the Flutter client.
/// Then initialize the SDK with AppMsgrClient.withUserToken(userToken: jwt).
class AppMsgrDemoConfig {
  static const apiKey = String.fromEnvironment(
    'APPMSGR_API_KEY',
    defaultValue: '',
  );

  static const tenantId = String.fromEnvironment(
    'APPMSGR_TENANT_ID',
    defaultValue: '',
  );

  static const baseUrl = String.fromEnvironment(
    'APPMSGR_BASE_URL',
    defaultValue: 'https://api.appmsgr.com',
  );

  static bool get isConfigured => apiKey.isNotEmpty && tenantId.isNotEmpty;
}
