import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/user_model.dart';

/// Appels HTTP de la feature auth (lèvent une `Failure`).
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiClient _api;

  Future<AuthSessionModel> login(String email, String password) async =>
      AuthSessionModel.fromJson(
        await _api.post<Map<String, dynamic>>(
          ApiEndpoints.authLogin,
          data: {'email': email, 'password': password},
        ),
      );

  /// Échange un jeton d'identité Firebase (connexion Google) contre une session.
  Future<AuthSessionModel> googleLogin(String idToken) async =>
      AuthSessionModel.fromJson(
        await _api.post<Map<String, dynamic>>(
          ApiEndpoints.authGoogle,
          data: {'id_token': idToken},
        ),
      );

  Future<void> register(Map<String, dynamic> body) =>
      _api.post<Map<String, dynamic>>(ApiEndpoints.authRegister, data: body);

  Future<AuthSessionModel> verifyEmail(String email, String code) async =>
      AuthSessionModel.fromJson(
        await _api.post<Map<String, dynamic>>(
          ApiEndpoints.authVerifyEmail,
          data: {'email': email, 'code': code},
        ),
      );

  Future<void> resendCode(String email) => _api.post<Map<String, dynamic>>(
    ApiEndpoints.authResendCode,
    data: {'email': email},
  );

  Future<void> forgotPassword(String email) => _api.post<Map<String, dynamic>>(
    ApiEndpoints.authForgotPassword,
    data: {'email': email},
  );

  Future<void> checkResetCode(String email, String code) =>
      _api.post<Map<String, dynamic>>(
        ApiEndpoints.authCheckResetCode,
        data: {'email': email, 'code': code},
      );

  Future<void> resetPassword(String email, String code, String password) =>
      _api.post<Map<String, dynamic>>(
        ApiEndpoints.authResetPassword,
        data: {'email': email, 'code': code, 'password': password},
      );

  Future<UserModel> me() async => UserModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.authMe),
  );

  Future<void> logout(String refresh) =>
      _api.post<void>(ApiEndpoints.authLogout, data: {'refresh': refresh});
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);
