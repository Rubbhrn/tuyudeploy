import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/services/supabase_session_service.dart';

void main() {
  test('Supabase configuration follows build-time defaults and overrides', () {
    const expectedUrl = String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://lneujxdrmmncacarzddy.supabase.co',
    );
    const expectedKey = String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: 'configured',
    );

    expect(SupabaseSessionService.projectUrl, expectedUrl);
    expect(
      SupabaseSessionService.isConfigured,
      expectedKey.trim().isNotEmpty,
    );
  });
}
