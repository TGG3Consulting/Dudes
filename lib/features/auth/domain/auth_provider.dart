import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ---------------------------------------------------------------------------
// Supabase client
// ---------------------------------------------------------------------------

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// ---------------------------------------------------------------------------
// Auth state stream
// ---------------------------------------------------------------------------

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

// ---------------------------------------------------------------------------
// Current user (synchronous, from current session)
// ---------------------------------------------------------------------------

final currentUserProvider = Provider<User?>((ref) {
  ref.watch(authStateProvider); // rebuild when auth changes
  return Supabase.instance.client.auth.currentUser;
});

// ---------------------------------------------------------------------------
// Is authenticated
// Fallback to synchronous currentSession during stream loading
// ---------------------------------------------------------------------------

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authAsync = ref.watch(authStateProvider);
  return authAsync.maybeWhen(
    data: (state) => state.session != null,
    orElse: () => Supabase.instance.client.auth.currentSession != null,
  );
});

// ---------------------------------------------------------------------------
// Profile (fetched from DB)
// ---------------------------------------------------------------------------

final profileProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  try {
    final response = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    return response;
  } catch (_) {
    return null;
  }
});

// ---------------------------------------------------------------------------
// Is admin (reads role from profile)
// ---------------------------------------------------------------------------

final isAdminProvider = Provider<bool>((ref) {
  final profileAsync = ref.watch(profileProvider);
  return profileAsync.maybeWhen(
    data: (profile) => profile?['role'] == 'admin',
    orElse: () => false,
  );
});

// ---------------------------------------------------------------------------
// Auth Notifier — sign in, sign up, sign out, reset password
// ---------------------------------------------------------------------------

class AuthNotifier extends AsyncNotifier<void> {
  SupabaseClient get _client => ref.read(supabaseClientProvider);

  @override
  Future<void> build() async {}

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    });
  }

  Future<AuthResponse?> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    final phoneNumber = phone == null ? null : registrationPhone(phone);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => _client.auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': fullName,
            if (phoneNumber != null) 'phone': phoneNumber,
          },
        ));
    state = result.whenData<void>((_) {});
    return result.valueOrNull;
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.signOut();
    });
  }

  Future<void> resetPassword(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.resetPasswordForEmail(email);
    });
  }

  Future<void> resendVerificationEmail(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.resend(type: OtpType.signup, email: email);
    });
  }
}

String? registrationPhone(String input) {
  final compact = input.replaceAll(RegExp(r'[\s()-]'), '');
  final nationalNumber = switch (compact) {
    _ when compact.startsWith('+374') => compact.substring(4),
    _ when compact.length == 9 && compact.startsWith('0') =>
      compact.substring(1),
    _ => compact,
  };
  if (!RegExp(r'^[0-9]{8}$').hasMatch(nationalNumber)) return null;
  return '+374$nationalNumber';
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, void>(AuthNotifier.new);
