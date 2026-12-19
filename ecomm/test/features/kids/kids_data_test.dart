import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/features/kids/data/kids_models.dart';
import 'package:ecomm/features/kids/data/kids_repository_impl.dart';
import 'package:ecomm/features/kids/domain/kids_entities.dart';
import 'package:ecomm/features/kids/domain/kids_repository.dart';
import 'package:ecomm/features/kids/presentation/providers/kids_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockKidsRepository extends Mock implements KidsRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(<Child>[]);
    registerFallbackValue(<String>{});
  });

  group('KidsJson', () {
    test('child : mappe tous les champs', () {
      final child = KidsJson.child(const {
        'id': 'c1',
        'first_name': 'Lina',
        'gender': 'girl',
        'age_range': '6-9',
      });
      expect(
        child,
        const Child(
          id: 'c1',
          firstName: 'Lina',
          gender: ChildGender.girl,
          ageRange: AgeRange.kid,
        ),
      );
    });

    test('child : prénom absent -> vide ; genre / âge inconnus -> null', () {
      expect(
        KidsJson.child(const {'gender': 'boy', 'age_range': '0-2'})!.firstName,
        '',
      );
      expect(KidsJson.child(const {'gender': 'x', 'age_range': '0-2'}), isNull);
      expect(
        KidsJson.child(const {'gender': 'boy', 'age_range': '99'}),
        isNull,
      );
      expect(KidsJson.child(const {}), isNull);
    });

    test('childToJson : prénom rogné, codes API, pas d\'id', () {
      expect(
        KidsJson.childToJson(
          const Child(
            id: 'c1',
            firstName: '  Adam ',
            gender: ChildGender.boy,
            ageRange: AgeRange.teen,
          ),
        ),
        {'first_name': 'Adam', 'gender': 'boy', 'age_range': '14-18'},
      );
    });

    test('interest : tons connus et repli sur bleu', () {
      Interest of(Object? tone) =>
          KidsJson.interest({'slug': 's', 'name': 'N', 'tone': tone});
      expect(of('pink').tone, InterestTone.pink);
      expect(of('green').tone, InterestTone.green);
      expect(of('yellow').tone, InterestTone.yellow);
      expect(of('blue').tone, InterestTone.blue);
      expect(of('violet').tone, InterestTone.blue);
      expect(of(null).tone, InterestTone.blue);
    });

    test('data : liste absente -> vide', () {
      expect(KidsJson.data(const {}), isEmpty);
      expect(
        KidsJson.data(const {
          'data': [
            {'a': 1},
          ],
        }),
        hasLength(1),
      );
    });

    test('AgeRange / ChildGender.fromCode', () {
      expect(AgeRange.fromCode('10-13'), AgeRange.preteen);
      expect(AgeRange.fromCode('nope'), isNull);
      expect(AgeRange.fromCode(null), isNull);
      expect(ChildGender.fromCode('girl'), ChildGender.girl);
      expect(ChildGender.fromCode(null), isNull);
    });
  });

  group('KidsRepositoryImpl', () {
    late MockApiClient api;
    late KidsRepositoryImpl repository;

    setUp(() {
      api = MockApiClient();
      repository = KidsRepositoryImpl(api);
    });

    test('interests : GET /api/interests', () async {
      when(() => api.get<Map<String, dynamic>>('/api/interests')).thenAnswer(
        (_) async => {
          'data': [
            {'slug': 'music', 'name': 'Musique', 'tone': 'pink'},
            {'slug': 'books', 'name': 'Livres', 'tone': 'green'},
          ],
        },
      );
      final items = await repository.interests();
      expect(items.map((i) => i.slug), ['music', 'books']);
      expect(items.first.tone, InterestTone.pink);
    });

    test('children : ignore les entrées invalides', () async {
      when(() => api.get<Map<String, dynamic>>('/api/children')).thenAnswer(
        (_) async => {
          'data': [
            {'id': '1', 'gender': 'boy', 'age_range': '3-5'},
            {'id': '2', 'gender': 'zzz', 'age_range': '3-5'},
          ],
        },
      );
      final items = await repository.children();
      expect(items, hasLength(1));
      expect(items.single.id, '1');
    });

    test('saveChildren : PUT {children: [...]}', () async {
      when(
        () => api.put<Map<String, dynamic>>(
          '/api/children',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'id': '9', 'gender': 'girl', 'age_range': '0-2'},
          ],
        },
      );
      final saved = await repository.saveChildren(const [
        Child(gender: ChildGender.girl, ageRange: AgeRange.baby),
      ]);
      expect(saved.single.id, '9');
      verify(
        () => api.put<Map<String, dynamic>>(
          '/api/children',
          data: {
            'children': [
              {'first_name': '', 'gender': 'girl', 'age_range': '0-2'},
            ],
          },
        ),
      ).called(1);
    });

    test('myInterests : renvoie les slugs', () async {
      when(
        () => api.get<Map<String, dynamic>>('/api/users/me/interests'),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'slug': 'music'},
            {'slug': 'books'},
          ],
        },
      );
      expect(await repository.myInterests(), {'music', 'books'});
    });

    test('saveInterests : PUT {interests: [slugs]}', () async {
      when(
        () => api.put<Map<String, dynamic>>(
          '/api/users/me/interests',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'slug': 'music'},
          ],
        },
      );
      expect(await repository.saveInterests({'music'}), {'music'});
      verify(
        () => api.put<Map<String, dynamic>>(
          '/api/users/me/interests',
          data: {
            'interests': ['music'],
          },
        ),
      ).called(1);
    });

    test('les erreurs de l\'API remontent', () async {
      when(
        () => api.get<Map<String, dynamic>>('/api/children'),
      ).thenThrow(const NetworkFailure());
      expect(repository.children(), throwsA(isA<NetworkFailure>()));
    });
  });

  group('KidsSaveController', () {
    late MockKidsRepository repo;
    late ProviderContainer container;

    setUp(() {
      repo = MockKidsRepository();
      container = ProviderContainer(
        overrides: [kidsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
    });

    test('état initial : AsyncData', () {
      expect(container.read(kidsSaveControllerProvider).hasValue, isTrue);
    });

    test('saveChildren succès -> true et invalide myChildren', () async {
      when(() => repo.children()).thenAnswer((_) async => const []);
      when(() => repo.saveChildren(any())).thenAnswer((_) async => const []);
      await container.read(myChildrenProvider.future);

      final ok = await container
          .read(kidsSaveControllerProvider.notifier)
          .saveChildren(const []);

      expect(ok, isTrue);
      expect(container.read(kidsSaveControllerProvider).hasError, isFalse);
      verify(() => repo.saveChildren(const [])).called(1);
      await container.read(myChildrenProvider.future);
      verify(() => repo.children()).called(2);
    });

    test('saveChildren échec -> false et état en erreur', () async {
      when(() => repo.saveChildren(any())).thenThrow(const NetworkFailure());

      final ok = await container
          .read(kidsSaveControllerProvider.notifier)
          .saveChildren(const []);

      expect(ok, isFalse);
      expect(
        container.read(kidsSaveControllerProvider).error,
        isA<NetworkFailure>(),
      );
    });

    test('saveInterests succès / échec', () async {
      when(() => repo.saveInterests(any())).thenAnswer((_) async => {'a'});
      final controller = container.read(kidsSaveControllerProvider.notifier);
      expect(await controller.saveInterests({'a'}), isTrue);

      when(
        () => repo.saveInterests(any()),
      ).thenThrow(const ValidationFailure('inconnu'));
      expect(await controller.saveInterests({'zz'}), isFalse);
      expect(
        container.read(kidsSaveControllerProvider).error,
        isA<ValidationFailure>(),
      );
    });

    test('un nouvel appel réussi efface l\'erreur précédente', () async {
      final controller = container.read(kidsSaveControllerProvider.notifier);
      when(
        () => repo.saveInterests(any()),
      ).thenThrow(DioException(requestOptions: RequestOptions()));
      await controller.saveInterests({'a'});
      expect(container.read(kidsSaveControllerProvider).hasError, isTrue);

      when(() => repo.saveInterests(any())).thenAnswer((_) async => {'a'});
      await controller.saveInterests({'a'});
      expect(container.read(kidsSaveControllerProvider).hasError, isFalse);
    });
  });
}
