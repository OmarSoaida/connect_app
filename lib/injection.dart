import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://qyqhfxfclyotgetemhwq.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF5cWhmeGZjbHlvdGdldGVtaHdxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1MTA3ODgsImV4cCI6MjA4MjA4Njc4OH0.f7BuHsdXaQY8plEH-Tj3LnHPTlIY0E2ug6j0Wv62EJM',
  );

  // Register Supabase client with GetIt
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
}
