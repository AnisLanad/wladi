import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/catalog/data/image_search_repository_impl.dart';
import 'package:ecomm/features/catalog/domain/image_search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

Map<String, dynamic> _product(String id) => {
  'id': id,
  'slug': 'produit-$id',
  'name': 'Produit $id',
  'price': '3500.00',
  'category': {'id': 8, 'name': 'Polos', 'slug': 'polos'},
};

void main() {
  late MockApiClient api;
  late ImageSearchRepositoryImpl repo;

  setUp(() {
    api = MockApiClient();
    repo = ImageSearchRepositoryImpl(api);
  });

  group('getConfig', () {
    test('GET config : enabled, max_upload_mb, quota objet', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.imageSearchConfig),
      ).thenAnswer(
        (_) async => {
          'enabled': true,
          'max_upload_mb': 5,
          'quota': {'limit': 10, 'used': 3, 'remaining': 7},
        },
      );
      final config = await repo.getConfig();
      expect(config.enabled, isTrue);
      expect(config.maxUploadMb, 5);
      expect(
        config.quota,
        const ImageSearchQuota(limit: 10, used: 3, remaining: 7),
      );
    });

    test(
      'quota null, max_upload_mb absent -> 8, enabled absent -> false',
      () async {
        when(
          () => api.get<Map<String, dynamic>>(ApiEndpoints.imageSearchConfig),
        ).thenAnswer((_) async => {'quota': null});
        final config = await repo.getConfig();
        expect(config.enabled, isFalse);
        expect(config.maxUploadMb, 8);
        expect(config.quota, isNull);
      },
    );

    test('enabled non booléen -> false', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.imageSearchConfig),
      ).thenAnswer((_) async => {'enabled': 'true', 'max_upload_mb': 6.0});
      final config = await repo.getConfig();
      expect(config.enabled, isFalse);
      expect(config.maxUploadMb, 6);
    });
  });

  group('search', () {
    test('POST multipart : champ image + nom de fichier', () async {
      when(
        () => api.multipart<Map<String, dynamic>>(
          any(),
          files: any(named: 'files'),
        ),
      ).thenAnswer((_) async => {'data': [], 'meta': {}});
      await repo.search([1, 2, 3], filename: 'photo.jpg');
      final captured =
          verify(
                () => api.multipart<Map<String, dynamic>>(
                  ApiEndpoints.imageSearch,
                  files: captureAny(named: 'files'),
                ),
              ).captured.single
              as Map<String, List<UploadFile>>;
      expect(captured.keys, ['image']);
      expect(captured['image']!.single.filename, 'photo.jpg');
      expect(captured['image']!.single.bytes, [1, 2, 3]);
    });

    test('renvoie le résultat parsé', () async {
      when(
        () => api.multipart<Map<String, dynamic>>(
          any(),
          files: any(named: 'files'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [_product('a')],
          'meta': {'match': 'similar'},
        },
      );
      final result = await repo.search([1], filename: 'a.png');
      expect(result.products.single.id, 'a');
      expect(result.match, ImageSearchMatch.similar);
    });
  });

  group('parseImageSearchQuota', () {
    test('non-objet -> null', () {
      expect(parseImageSearchQuota(null), isNull);
      expect(parseImageSearchQuota('x'), isNull);
      expect(parseImageSearchQuota([1]), isNull);
    });

    test('champs manquants -> 0', () {
      expect(
        parseImageSearchQuota({'limit': 5}),
        const ImageSearchQuota(limit: 5, used: 0, remaining: 0),
      );
    });
  });

  group('parseImageSearchResult', () {
    test('similar + produits + catégorie + quota', () {
      final result = parseImageSearchResult({
        'data': [_product('a'), _product('b')],
        'meta': {
          'match': 'similar',
          'category': {'id': 8, 'name': 'Polos', 'slug': 'polos'},
          'quota': {'limit': 10, 'used': 1, 'remaining': 9},
        },
      });
      expect(result.products.map((p) => p.id), ['a', 'b']);
      expect(result.products.first.price, 3500);
      expect(result.match, ImageSearchMatch.similar);
      expect(result.category!.slug, 'polos');
      expect(result.quota!.remaining, 9);
      expect(result.isEmpty, isFalse);
    });

    test('approximate', () {
      final result = parseImageSearchResult({
        'data': [_product('a')],
        'meta': {'match': 'approximate'},
      });
      expect(result.match, ImageSearchMatch.approximate);
    });

    test('match inconnu ou absent -> none', () {
      expect(
        parseImageSearchResult({
          'data': [_product('a')],
          'meta': {'match': 'wat'},
        }).match,
        ImageSearchMatch.none,
      );
      expect(
        parseImageSearchResult({
          'data': [_product('a')],
        }).match,
        ImageSearchMatch.none,
      );
    });

    test('aucun produit : match forcé à none', () {
      final result = parseImageSearchResult({
        'data': [],
        'meta': {'match': 'similar'},
      });
      expect(result.match, ImageSearchMatch.none);
      expect(result.isEmpty, isTrue);
    });

    test('données mal formées tolérées', () {
      final result = parseImageSearchResult({'data': 'oops', 'meta': 3});
      expect(result.products, isEmpty);
      expect(result.category, isNull);
      expect(result.quota, isNull);

      final partial = parseImageSearchResult({
        'data': [_product('a'), 'junk', 42],
        'meta': {'match': 'similar', 'category': 'x', 'quota': 'y'},
      });
      expect(partial.products.single.id, 'a');
      expect(partial.category, isNull);
      expect(partial.quota, isNull);
    });

    test('objet vide', () {
      final result = parseImageSearchResult({});
      expect(result.products, isEmpty);
      expect(result.match, ImageSearchMatch.none);
    });
  });

  test('ImageSearchMatch.fromApi', () {
    expect(ImageSearchMatch.fromApi('similar'), ImageSearchMatch.similar);
    expect(
      ImageSearchMatch.fromApi('approximate'),
      ImageSearchMatch.approximate,
    );
    expect(ImageSearchMatch.fromApi(null), ImageSearchMatch.none);
    expect(ImageSearchMatch.fromApi('none'), ImageSearchMatch.none);
  });
}
