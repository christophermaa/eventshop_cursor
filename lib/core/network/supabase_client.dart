import 'package:supabase_flutter/supabase_flutter.dart';

/// Provides a convenient way to access the global Supabase client instance.
/// 
/// While Supabase.instance can be used directly, this class can be extended
/// in the future if more complex Supabase client management is needed,
/// or if you want to provide a mockable interface for testing.
class SupabaseClientProvider {
  SupabaseClientProvider._(); // Private constructor

  /// Gets the current Supabase client instance.
  /// Make sure Supabase has been initialized in main.dart before calling this.
  static SupabaseClient get client => Supabase.instance.client;

  // You could add helper methods here if needed, for example:
  // static GoTrueClient get auth => client.auth;
  // static SupabaseStorageClient get storage => client.storage;
  // static PostgrestClient get functions => client.functions;
} 