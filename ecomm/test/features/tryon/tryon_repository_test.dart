import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/features/tryon/data/tryon_repository_impl.dart';
import 'package:ecomm/features/tryon/domain/tryon_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late TryOnRepositoryImpl repo;

  setUp(() {
    api = MockApiClient();
    repo = TryOnRepositoryImpl(api);
  });

  test('config : GET /api/tryon/config', () async {
    when(
      () => api.get<Map<String, dynamic>>('/api/tryon/config'),
    ).thenAnswer(
      (_) async => {
        'enabled': true,
        'mannequins': [
          {'age_range': '6-9', 'label': '6–9 ans'},
        ],
        'quota': null,
      },
    );
    final config = await repo.config();
    expect(config.enabled, isTrue);
    expect(config.mannequins.single.ageRange, '6-9');
    expect(config.quota, isNull);
  });

  test('create : POST /api/tryon avec product_ids et mannequin', () async {
    when(
      () => api.post<Map<String, dynamic>>(
        '/api/tryon',
        data: any(named: 'data'),
      ),
    ).thenAnswer(
      (_) async => {
        'id': 'r1',
        'status': 'pending',
        'mannequin': '3-5',
        'items': [
          {'product_id': 'p1', 'name': 'A', 'slot': 'top'},
        ],
        'quota': {'limit': 5, 'used': 1, 'remaining': 4},
      },
    );
    final result = await repo.create(productIds: ['p1', 'p2'], mannequin: '3-5');
    expect(result.id, 'r1');
    expect(result.status, TryOnStatus.pending);
    expect(result.quota!.used, 1);
    verify(
      () => api.post<Map<String, dynamic>>(
        '/api/tryon',
        data: {
          'product_ids': ['p1', 'p2'],
          'mannequin': '3-5',
        },
      ),
    ).called(1);
  });

  test('result : GET /api/tryon/<id> (identifiant encodé)', () async {
    when(
      () => api.get<Map<String, dynamic>>('/api/tryon/abc'),
    ).thenAnswer((_) async => {'id': 'abc', 'status': 'succeeded', 'image_url': 'https://x.test/a.webp'});
    final result = await repo.result('abc');
    expect(result.status, TryOnStatus.succeeded);
    expect(result.imageUrl, 'https://x.test/a.webp');
  });

  test('les Failure de l\'ApiClient remontent telles quelles', () async {
    when(
      () => api.post<Map<String, dynamic>>(
        '/api/tryon',
        data: any(named: 'data'),
      ),
    ).thenThrow(const TooManyRequestsFailure('Quota', 'TRYON_QUOTA_EXCEEDED'));
    await expectLater(
      repo.create(productIds: ['p'], mannequin: '6-9'),
      throwsA(
        isA<TooManyRequestsFailure>().having(
          (f) => f.code,
          'code',
          'TRYON_QUOTA_EXCEEDED',
        ),
      ),
    );
  });
}
