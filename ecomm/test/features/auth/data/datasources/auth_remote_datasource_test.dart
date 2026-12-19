import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late AuthRemoteDataSource datasource;

  setUp(() {
    api = MockApiClient();
    datasource = AuthRemoteDataSource(api);
  });

  test(
    'googleLogin poste {id_token} sur /api/auth/google et parse la session',
    () async {
      when(
        () => api.post<Map<String, dynamic>>(any(), data: any(named: 'data')),
      ).thenAnswer(
        (_) async => {
          'access': 'a',
          'refresh': 'r',
          'user': {
            'id': 'u-1',
            'email': 'sara@example.com',
            'role': 'customer',
            'has_password': false,
          },
        },
      );

      final session = await datasource.googleLogin('firebase-jwt');

      expect(session.access, 'a');
      expect(session.refresh, 'r');
      expect(session.user.hasPassword, isFalse);
      verify(
        () => api.post<Map<String, dynamic>>(
          '/api/auth/google',
          data: {'id_token': 'firebase-jwt'},
        ),
      ).called(1);
    },
  );

  test('authGoogle est une route publique', () {
    expect(ApiEndpoints.authGoogle, '/api/auth/google');
    expect(ApiEndpoints.publicAuthPaths, contains(ApiEndpoints.authGoogle));
  });
}
