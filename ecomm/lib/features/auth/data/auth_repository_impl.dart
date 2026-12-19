import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/social_sign_in.dart';
import '../domain/user.dart';
import 'datasources/auth_remote_datasource.dart';
import 'models/user_model.dart';
import 'social/firebase_social_sign_in.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._tokens, this._social);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;
  final SocialSignIn _social;

  Future<User> _openSession(AuthSessionModel session) async {
    await _tokens.save(
      StoredTokens(access: session.access, refresh: session.refresh),
    );
    return session.user.toEntity();
  }

  @override
  Future<bool> hasSession() async => (await _tokens.read()) != null;

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async =>
      _openSession(await _remote.login(email.trim().toLowerCase(), password));

  @override
  Future<User?> signInWithGoogle() async {
    final idToken = await _social.googleIdToken();
    if (idToken == null) return null;
    return _openSession(await _remote.googleLogin(idToken));
  }

  @override
  Future<void> register(RegisterParams params) => _remote.register({
    'email': params.email.trim().toLowerCase(),
    'password': params.password,
    'first_name': params.firstName.trim(),
    'last_name': params.lastName.trim(),
    if (params.phone != null && params.phone!.trim().isNotEmpty)
      'phone': params.phone!.trim(),
  });

  @override
  Future<User> verifyEmail({
    required String email,
    required String code,
  }) async => _openSession(await _remote.verifyEmail(email, code));

  @override
  Future<void> resendVerificationCode(String email) =>
      _remote.resendCode(email);

  @override
  Future<void> requestPasswordReset(String email) =>
      _remote.forgotPassword(email.trim().toLowerCase());

  @override
  Future<void> checkResetCode({required String email, required String code}) =>
      _remote.checkResetCode(email, code);

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _remote.resetPassword(email, code, password);

  @override
  Future<User> fetchCurrentUser() async => (await _remote.me()).toEntity();

  @override
  Future<void> clearLocalSession() => _tokens.clear();

  @override
  Future<void> signOut() async {
    final refresh = await _tokens.readRefresh();
    // La purge locale prime : la révocation serveur est best-effort.
    await _tokens.clear();
    if (refresh == null) return;
    try {
      await _remote.logout(refresh);
    } catch (error) {
      debugPrint('Révocation du refresh token impossible : $error');
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(tokenStorageProvider),
    ref.watch(socialSignInProvider),
  ),
);
