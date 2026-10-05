// OneSignal App ID is the public identifier — safe for client bundle.
// Replace with your actual App ID from OneSignal dashboard.
// OneSignal REST API Key is SECRET — stored only in Supabase Edge Function env vars.
class AppConfig {
  static const oneSignalAppId = String.fromEnvironment(
    'ONESIGNAL_APP_ID',
    defaultValue: '4229ed86-af4a-4793-ba89-84854b0298f8',
  );
}
