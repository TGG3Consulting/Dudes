import 'dart:convert';

import 'package:dudes_barber/features/auth/domain/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MemoryAuthStorage implements GotrueAsyncStorage {
  final _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _items[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _items.remove(key);
  }
}

void main() {
  test('Armenian phone input is stored in international format', () {
    expect(registrationPhone('55 12 34 56'), '+37455123456');
    expect(registrationPhone('+374 (55) 12-34-56'), '+37455123456');
    expect(registrationPhone('055123456'), '+37455123456');
    expect(registrationPhone('+374'), isNull);
  });

  test('Signup before email confirmation sends one Auth request with phone',
      () async {
    final requests = <http.Request>[];
    final client = SupabaseClient(
      'https://signup.example.invalid',
      'test-key',
      authOptions: AuthClientOptions(pkceAsyncStorage: _MemoryAuthStorage()),
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({
            'id': '00000000-0000-4000-8000-000000000001',
            'email': 'signup@example.invalid',
            'aud': 'authenticated',
            'created_at': '2026-12-08T00:00:00Z',
            'user_metadata': {},
            'app_metadata': {},
          }),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    final scope = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(client.dispose);
    addTearDown(scope.dispose);

    final notifier = scope.read(authNotifierProvider.notifier);
    final result = await notifier.signUp(
      email: 'signup@example.invalid',
      password: 'Test-fixture-7',
      fullName: 'Signup Fixture',
      phone: '+374 (55) 12-34-56',
    );

    final signupState = scope.read(authNotifierProvider);
    expect(signupState.hasError, isFalse,
        reason: signupState.error?.toString());
    expect(result?.user?.email, 'signup@example.invalid');
    expect(result?.session, isNull);
    expect(requests.map((request) => request.url.path), ['/auth/v1/signup']);
    expect((jsonDecode(requests.single.body) as Map)['data'], {
      'full_name': 'Signup Fixture',
      'phone': '+37455123456',
    });
  });
}
