import 'package:supabase_flutter/supabase_flutter.dart';

/// Initializes and exposes the configured Supabase client.
class SupabaseService {
  static const String _url = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Whether both required Supabase values were provided at launch.
  static bool get isConfigured => _url.isNotEmpty && _publishableKey.isNotEmpty;

  /// Initializes Supabase when both configuration values are available.
  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(url: _url, publishableKey: _publishableKey);
  }

  /// Signs in anonymously unless the client already has an authenticated user.
  static Future<void> ensureAnonymousSession() async {
    final client = Supabase.instance.client;
    if (client.auth.currentUser != null) return;
    final response = await client.auth.signInAnonymously();
    if (response.user == null) {
      throw StateError('Supabase did not create an anonymous user.');
    }
  }

  /// Returns the initialized Supabase client.
  static SupabaseClient get client => Supabase.instance.client;
}
