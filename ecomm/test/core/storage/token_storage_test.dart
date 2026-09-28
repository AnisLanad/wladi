import 'package:ecomm/core/storage/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage secureStorage;
  late TokenStorage tokenStorage;

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() {
    secureStorage = MockFlutterSecureStorage();
    tokenStorage = TokenStorage(secureStorage);
  });

  test(
    'read() renvoie les jetons quand access et refresh sont presents',
    () async {
      when(
        () => secureStorage.read(key: 'auth.access_token'),
      ).thenAnswer((_) async => 'access-1');
      when(
        () => secureStorage.read(key: 'auth.refresh_token'),
      ).thenAnswer((_) async => 'refresh-1');

      final tokens = await tokenStorage.read();

      expect(tokens, isNotNull);
      expect(tokens!.access, 'access-1');
      expect(tokens.refresh, 'refresh-1');
    },
  );

  test('read() renvoie null si le refresh token est absent', () async {
    when(
      () => secureStorage.read(key: 'auth.access_token'),
    ).thenAnswer((_) async => 'access-1');
    when(
      () => secureStorage.read(key: 'auth.refresh_token'),
    ).thenAnswer((_) async => null);

    expect(await tokenStorage.read(), isNull);
  });

  test('read() renvoie null si l acces token est absent', () async {
    when(
      () => secureStorage.read(key: 'auth.access_token'),
    ).thenAnswer((_) async => null);
    when(
      () => secureStorage.read(key: 'auth.refresh_token'),
    ).thenAnswer((_) async => 'refresh-1');

    expect(await tokenStorage.read(), isNull);
  });

  test('save() ecrit les deux jetons', () async {
    when(
      () => secureStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});

    await tokenStorage.save(const StoredTokens(access: 'a', refresh: 'r'));

    verify(
      () => secureStorage.write(key: 'auth.access_token', value: 'a'),
    ).called(1);
    verify(
      () => secureStorage.write(key: 'auth.refresh_token', value: 'r'),
    ).called(1);
  });

  test('clear() supprime les deux jetons', () async {
    when(
      () => secureStorage.delete(key: any(named: 'key')),
    ).thenAnswer((_) async {});

    await tokenStorage.clear();

    verify(() => secureStorage.delete(key: 'auth.access_token')).called(1);
    verify(() => secureStorage.delete(key: 'auth.refresh_token')).called(1);
  });

  test('readAccess() lit uniquement le jeton d acces', () async {
    when(
      () => secureStorage.read(key: 'auth.access_token'),
    ).thenAnswer((_) async => 'access-1');

    expect(await tokenStorage.readAccess(), 'access-1');
  });

  test('readRefresh() lit uniquement le refresh token', () async {
    when(
      () => secureStorage.read(key: 'auth.refresh_token'),
    ).thenAnswer((_) async => 'refresh-1');

    expect(await tokenStorage.readRefresh(), 'refresh-1');
  });
}
