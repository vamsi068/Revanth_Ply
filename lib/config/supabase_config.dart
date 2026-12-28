class SupabaseConfig {
  SupabaseConfig._();

  static const String restBaseUrl = String.fromEnvironment(
    'SUPABASE_REST_URL',
    defaultValue: 'https://tzwakrqshmqnwybwxcnb.supabase.co/rest/v1',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_XefuR94Y6CRI_94nx-zlJA_JkKIScD4',
  );
}
