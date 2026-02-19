import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL'; // Will be from .env
  static const String supabaseAnonKey = 'YOUR_ANON_KEY'; // Will be from .env

  static late final SupabaseClient client;

 static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );

    client = Supabase.instance.client;
  }

  // Auth helpers
  static User? get currentUser => client.auth.currentUser;
  static bool get isAuthenticated => currentUser != null;
  
  // Get auth state stream
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
}
