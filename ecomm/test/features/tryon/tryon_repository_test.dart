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

  group('report', () {
    test('POST /api/tryon/<id>/report avec motif et commentaire épuré', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          '/api/tryon/r1/report',
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => {'reported': true});
      await repo.report(
        'r1',
        reason: TryOnReportReason.distorted,
        comment: '  Un bras en trop \n',
      );
      verify(
        () => api.post<Map<String, dynamic>>(
          '/api/tryon/r1/report',
          data: {'reason': 'distorted', 'comment': 'Un bras en trop'},
        ),
      ).called(1);
    });

    test('commentaire absent : chaîne vide envoyée', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => <String, dynamic>{});
      await repo.report('r1', reason: TryOnReportReason.other);
      verify(
        () => api.post<Map<String, dynamic>>(
          '/api/tryon/r1/report',
          data: {'reason': 'other', 'comment': ''},
        ),
      ).called(1);
    });

    test('identifiant encodé dans l\'URL', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => <String, dynamic>{});
      await repo.report('a/b c', reason: TryOnReportReason.other);
      verify(
        () => api.post<Map<String, dynamic>>(
          '/api/tryon/a%2Fb%20c/report',
          data: any(named: 'data'),
        ),
      ).called(1);
    });

    test('les Failure remontent telles quelles', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => throw const NotFoundFailure('Rendu introuvable', 'NOT_FOUND'),
      );
      await expectLater(
        repo.report('x', reason: TryOnReportReason.inaccurate),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('result : reported lu depuis le JSON (absent = false)', () async {
      when(() => api.get<Map<String, dynamic>>('/api/tryon/a')).thenAnswer(
        (_) async => {'id': 'a', 'status': 'succeeded', 'reported': true},
      );
      when(() => api.get<Map<String, dynamic>>('/api/tryon/b')).thenAnswer(
        (_) async => {'id': 'b', 'status': 'succeeded'},
      );
      expect((await repo.result('a')).reported, isTrue);
      expect((await repo.result('b')).reported, isFalse);
    });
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
