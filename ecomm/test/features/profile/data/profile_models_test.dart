import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/auth/data/models/user_model.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:ecomm/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:ecomm/features/profile/data/models/profile_models.dart';
import 'package:ecomm/features/profile/data/profile_repository_impl.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

const userJson = {
  'id': 'u-1',
  'email': 'sara@example.com',
  'first_name': 'Sara',
  'last_name': 'Ali',
  'birth_date': '1990-05-01',
  'gender': 'female',
  'avatar_url': '',
  'role': 'customer',
};

void main() {
  group('UserModel (birth_date / gender)', () {
    test('parse birth_date et gender', () {
      final user = UserModel.fromJson(userJson).toEntity();
      expect(user.birthDate, DateTime(1990, 5, 1));
      expect(user.gender, Gender.female);
    });

    test('valeurs absentes, vides ou inconnues -> null', () {
      final none = UserModel.fromJson({
        'id': 'u',
        'email': 'a@b.co',
      }).toEntity();
      expect(none.birthDate, isNull);
      expect(none.gender, isNull);
      final weird = UserModel.fromJson({
        'id': 'u',
        'email': 'a@b.co',
        'birth_date': 'pas-une-date',
        'gender': 'other',
      }).toEntity();
      expect(weird.birthDate, isNull);
      expect(weird.gender, isNull);
    });

    test('Gender.fromApi', () {
      expect(Gender.fromApi('male'), Gender.male);
      expect(Gender.fromApi(''), isNull);
      expect(Gender.fromApi(null), isNull);
    });
  });

  group('modèles du profil', () {
    test('UserPreferencesModel : défauts fr / push / email / pas de SMS', () {
      final prefs = UserPreferencesModel.fromJson({}).toEntity();
      expect(prefs.language, AppLanguage.fr);
      expect(prefs.notifyPush, isTrue);
      expect(prefs.notifyEmail, isTrue);
      expect(prefs.notifySms, isFalse);
    });

    test('UserPreferencesModel : lecture snake_case et langue inconnue', () {
      final prefs = UserPreferencesModel.fromJson({
        'language': 'en',
        'notify_push': false,
        'notify_email': false,
        'notify_sms': true,
        'updated_at': '2026-01-01T00:00:00Z',
      }).toEntity();
      expect(prefs.language, AppLanguage.en);
      expect(prefs.notifyPush, isFalse);
      expect(prefs.notifySms, isTrue);
      expect(AppLanguage.fromApi('de'), AppLanguage.fr);
      expect(AppLanguage.fromApi(null), AppLanguage.fr);
    });

    test('UserPreferencesModel.toJson : clés snake_case', () {
      final json = UserPreferencesModel.fromEntity(
        const UserPreferences(language: AppLanguage.en, notifySms: true),
      ).toJson();
      expect(json, {
        'language': 'en',
        'notify_push': true,
        'notify_email': true,
        'notify_sms': true,
      });
    });

    test('ProfileSummaryModel', () {
      final summary = ProfileSummaryModel.fromJson({
        'orders': 3,
        'cart': 2,
        'favorites': 5,
      }).toEntity();
      expect(summary, const ProfileSummary(orders: 3, cart: 2, favorites: 5));
      expect(ProfileSummaryModel.fromJson({}).toEntity().orders, 0);
    });

    test('ContentPageModel : date ISO, corps par défaut', () {
      final page = ContentPageModel.fromJson({
        'slug': 'faq',
        'title': 'FAQ',
        'updated_at': '2026-03-04T10:00:00Z',
      }).toEntity();
      expect(page.slug, 'faq');
      expect(page.body, '');
      expect(page.updatedAt, DateTime.utc(2026, 3, 4, 10));
      expect(
        ContentPageModel.fromJson({
          'slug': 'a',
          'title': 'b',
        }).toEntity().updatedAt,
        isNull,
      );
    });
  });

  group('ProfileRemoteDataSource.profileBody', () {
    test('date yyyy-MM-dd, champs rognés', () {
      final body = ProfileRemoteDataSource.profileBody(
        ProfileUpdate(
          firstName: ' Sara ',
          lastName: ' Ali ',
          phone: ' 0555123456 ',
          birthDate: DateTime(1990, 5, 1),
          gender: Gender.female,
        ),
      );
      expect(body, {
        'first_name': 'Sara',
        'last_name': 'Ali',
        'phone': '0555123456',
        'birth_date': '1990-05-01',
        'gender': 'female',
      });
    });

    test('téléphone vide -> null, genre null -> "", date null -> null', () {
      for (final phone in <String?>[null, '', '   ']) {
        final body = ProfileRemoteDataSource.profileBody(
          ProfileUpdate(firstName: 'a', lastName: 'b', phone: phone),
        );
        expect(body['phone'], isNull);
        expect(body['gender'], '');
        expect(body['birth_date'], isNull);
      }
    });

    test('mois et jour sur deux chiffres', () {
      final body = ProfileRemoteDataSource.profileBody(
        ProfileUpdate(
          firstName: 'a',
          lastName: 'b',
          birthDate: DateTime(2001, 1, 2),
        ),
      );
      expect(body['birth_date'], '2001-01-02');
    });
  });

  group('appels HTTP', () {
    late MockApiClient api;
    late ProfileRemoteDataSource remote;

    setUp(() {
      api = MockApiClient();
      remote = ProfileRemoteDataSource(api);
    });

    test('updateProfile : PATCH /users/me et User renvoyé', () async {
      when(
        () => api.patch<Map<String, dynamic>>(
          ApiEndpoints.usersMe,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => userJson);
      final user = await remote.updateProfile(
        const ProfileUpdate(firstName: 'Sara', lastName: 'Ali'),
      );
      expect(user.gender, Gender.female);
      final data =
          verify(
                () => api.patch<Map<String, dynamic>>(
                  ApiEndpoints.usersMe,
                  data: captureAny(named: 'data'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(data['first_name'], 'Sara');
    });

    test('uploadAvatar : champ avatar', () async {
      when(
        () => api.upload<Map<String, dynamic>>(
          any(),
          field: any(named: 'field'),
          bytes: any(named: 'bytes'),
          filename: any(named: 'filename'),
        ),
      ).thenAnswer((_) async => userJson);
      await remote.uploadAvatar([1, 2], 'a.png');
      verify(
        () => api.upload<Map<String, dynamic>>(
          ApiEndpoints.usersMeAvatar,
          field: 'avatar',
          bytes: [1, 2],
          filename: 'a.png',
        ),
      ).called(1);
    });

    test('removeAvatar : DELETE /users/me/avatar', () async {
      when(
        () => api.delete<Map<String, dynamic>>(ApiEndpoints.usersMeAvatar),
      ).thenAnswer((_) async => userJson);
      expect((await remote.removeAvatar()).id, 'u-1');
    });

    test('changePassword : corps current_password / new_password', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.usersMeChangePassword,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => {'message': 'ok'});
      await remote.changePassword('old', 'new');
      verify(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.usersMeChangePassword,
          data: {'current_password': 'old', 'new_password': 'new'},
        ),
      ).called(1);
    });

    test('deleteAccount : DELETE /users/me avec le mot de passe', () async {
      when(
        () => api.delete<void>(ApiEndpoints.usersMe, data: any(named: 'data')),
      ).thenAnswer((_) async {});
      await remote.deleteAccount('secret');
      verify(
        () => api.delete<void>(
          ApiEndpoints.usersMe,
          data: {'password': 'secret'},
        ),
      ).called(1);
    });

    test('preferences / updatePreferences / summary', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.usersMePreferences),
      ).thenAnswer((_) async => {'language': 'en'});
      when(
        () => api.patch<Map<String, dynamic>>(
          ApiEndpoints.usersMePreferences,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => {'language': 'fr', 'notify_sms': true});
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.usersMeSummary),
      ).thenAnswer((_) async => {'orders': 1, 'cart': 2, 'favorites': 3});

      expect((await remote.preferences()).language, AppLanguage.en);
      final saved = await remote.updatePreferences(
        const UserPreferences(notifySms: true),
      );
      expect(saved.notifySms, isTrue);
      expect((await remote.summary()).favorites, 3);
    });

    test('pages : lit data (tolère l\'absence)', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.contentPages),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'slug': 'faq', 'title': 'FAQ'},
            {'slug': 'terms', 'title': 'CGU'},
          ],
        },
      );
      final pages = await remote.pages();
      expect(pages.map((p) => p.slug), ['faq', 'terms']);

      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.contentPages),
      ).thenAnswer((_) async => <String, dynamic>{});
      expect(await remote.pages(), isEmpty);
    });

    test('page(slug)', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.contentPage('faq')),
      ).thenAnswer(
        (_) async => {'slug': 'faq', 'title': 'FAQ', 'body': 'Texte'},
      );
      final page = await remote.page('faq');
      expect(page.body, 'Texte');
    });

    test('contact : champs facultatifs omis quand vides', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.supportContact,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => {'id': 1});
      await remote.contact(
        const ContactRequest(
          subject: SupportSubject.payment,
          message: '  Bonjour  ',
          orderNumber: '  ',
          phone: '',
        ),
      );
      await remote.contact(
        const ContactRequest(
          subject: SupportSubject.other,
          message: 'Bonjour',
          orderNumber: 'lj-1',
          phone: '0555123456',
        ),
      );
      final calls = verify(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.supportContact,
          data: captureAny(named: 'data'),
        ),
      ).captured;
      expect(calls[0], {'subject': 'payment', 'message': 'Bonjour'});
      expect(calls[1], {
        'subject': 'other',
        'message': 'Bonjour',
        'order_number': 'lj-1',
        'phone': '0555123456',
      });
    });

    test('RemoteProfileRepository délègue au datasource', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.usersMeSummary),
      ).thenAnswer((_) async => {'orders': 4});
      final repository = RemoteProfileRepository(remote);
      expect((await repository.summary()).orders, 4);
    });
  });
}
