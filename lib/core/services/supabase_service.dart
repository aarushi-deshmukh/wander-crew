import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Singleton accessor for the Supabase client
class SupabaseService {
  SupabaseService._();

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static GoTrueClient get auth   => client.auth;

  // Current authenticated user ID
  static String? get currentUserId => auth.currentUser?.id;
  static bool    get isAuthenticated => auth.currentUser != null;
}
