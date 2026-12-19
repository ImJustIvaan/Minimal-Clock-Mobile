import 'package:flutter_authgear/flutter_authgear.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Bridges Authgear's hosted login into a real Supabase session for the
/// user's original (pre-Authgear-migration) Supabase Auth user id, via the
/// `authgear-exchange` Edge Function. After a successful [signIn], every
/// other Supabase call in the app (RLS, `subscriptions`, countdowns, ...)
/// works exactly as it did before — this is the only place that changes.
class AuthgearService {
  AuthgearService._();
  static final instance = AuthgearService._();

  static const _clientId = 'f69d62ffe31ab0b3';
  static const _endpoint = 'https://auth.gominimal.app';
  // Registered as this Client Application's Authorized Redirect URI in the
  // Authgear Portal. Used as-is on both iOS (ASWebAuthenticationSession,
  // which claims the scheme for the duration of the session without any
  // Info.plist registration) and Android (an intent-filter for this exact
  // scheme is added on OAuthCoordinatorActivity in AndroidManifest.xml).
  static const redirectUri = 'com.ImJustIvaan.MimClock://host/path';

  final authgear = Authgear(clientID: _clientId, endpoint: _endpoint);
  bool _configured = false;

  Future<void> configure() async {
    if (_configured) return;
    await authgear.configure();
    _configured = true;
  }

  /// Opens Authgear's hosted login page (password, magic link/OTP, Google,
  /// and Apple are all configured there — this app has no sign-in UI of its
  /// own beyond the single "Continue" button that calls this), then
  /// exchanges the resulting Authgear session for a Supabase one.
  Future<void> signIn() async {
    await configure();
    await authgear.authenticate(redirectURI: redirectUri);
    final accessToken = authgear.accessToken;
    if (accessToken == null) {
      throw StateError('Authgear sign-in did not return an access token');
    }

    final result = await SupabaseService.client.functions.invoke(
      'authgear-exchange',
      body: {'authgearAccessToken': accessToken},
    );
    final data = result.data as Map<String, dynamic>?;
    final error = data?['error'] as String?;
    if (error != null) throw StateError(error);
    final email = data?['email'] as String?;
    final hashedToken = data?['hashedToken'] as String?;
    if (email == null || hashedToken == null) {
      throw StateError('authgear-exchange returned an unexpected response');
    }

    await SupabaseService.client.auth.verifyOTP(
      email: email,
      tokenHash: hashedToken,
      type: OtpType.magiclink,
    );
  }

  /// Signs out of both Authgear and Supabase so neither session lingers.
  Future<void> signOut() async {
    try {
      await authgear.logout(force: true);
    } catch (_) {
      // Non-fatal — still clear the local Supabase session below.
    }
    await SupabaseService.client.auth.signOut();
  }
}
