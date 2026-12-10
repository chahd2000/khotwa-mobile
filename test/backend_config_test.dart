import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/core/config/backend_config.dart';

void main() {
  test('URL Supabase nettoyée', () {
    const ok = 'https://abc123.supabase.co';
    expect(BackendConfig.normalizeUrl(' https://abc123.supabase.co/ \n'), ok);
    expect(BackendConfig.normalizeUrl('https://abc123.supabase.co/rest/v1/'), ok);
    expect(BackendConfig.normalizeUrl('abc123.supabase.co'), ok);
    expect(BackendConfig.normalizeUrl('https://supabase.com/dashboard/project/abc123/settings/api'), ok);
  });
}
