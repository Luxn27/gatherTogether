import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/supabase_service.dart';
import 'strings.dart';

/// Starts GatherTogether and initializes Supabase when configured.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initializationError;
  final supabaseConfigured = SupabaseService.isConfigured;

  if (supabaseConfigured) {
    try {
      await SupabaseService.initialize();
      await SupabaseService.ensureAnonymousSession();
    } on Exception {
      initializationError = AppStrings.supabaseInitializationFailed;
    }
  }

  runApp(
    ProviderScope(
      child: GatherTogetherApp(
        supabaseConfigured: supabaseConfigured,
        initializationError: initializationError,
      ),
    ),
  );
}

/// Provides the app theme and initial Supabase setup status.
class GatherTogetherApp extends StatelessWidget {
  /// Creates the root widget with its startup connection state.
  const GatherTogetherApp({
    super.key,
    required this.supabaseConfigured,
    this.initializationError,
  });

  /// Whether Supabase credentials were supplied at launch.
  final bool supabaseConfigured;

  /// Startup error to show if Supabase initialization failed.
  final String? initializationError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5746C8)),
        useMaterial3: true,
      ),
      home: HomeScreen(
        supabaseConfigured: supabaseConfigured,
        initializationError: initializationError,
      ),
    );
  }
}
