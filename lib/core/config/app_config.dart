// ============================================================
// WanderCrew — App Configuration
// ============================================================
// TODO: Replace placeholder values with your real credentials
// Supabase: https://app.supabase.com → Settings → API
// Firebase: https://console.firebase.google.com
// ============================================================

class AppConfig {
  AppConfig._();

  // ── Supabase ─────────────────────────────────────────────
  static const String supabaseUrl = 'https://xlpzcynxyhlxgyvvhaqg.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhscHpjeW54eWhseGd5dnZoYXFnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIwODk2MjYsImV4cCI6MjA4NzY2NTYyNn0.Te6eRArFrN85BoahidkKVai48NrFoVDOlXFTtcXq4aU';

  // ── Firebase (see google-services.json / GoogleService-Info.plist) ─
  // Firebase is configured via native config files. No additional
  // keys needed here for Storage + FCM. Place your:
  //   Android: android/app/google-services.json
  //   iOS:     ios/Runner/GoogleService-Info.plist

  // ── Firebase Storage Bucket ──────────────────────────────
  static const String firebaseStorageBucket = 'YOUR_PROJECT_ID.appspot.com';

  // ── Storage Paths ────────────────────────────────────────
  static const String storageProfilePath = 'profiles';
  static const String storageTripCoversPath = 'trips/covers';
  static const String storagePostsPath = 'trips/posts';
  static const String storageStoriesPath = 'trips/stories';
  static const String storageVaultPath = 'trips/vault';

  // ── App Info ─────────────────────────────────────────────
  static const String appName = 'WanderCrew';
  static const String appVersion = '1.0.0';

  // ── Feature Flags ────────────────────────────────────────
  static const bool enableRealtime = true;
  static const bool enableOfflineCache = true;
  static const bool enablePushNotifications = true;
}
