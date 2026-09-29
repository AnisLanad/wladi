import 'package:ecomm/features/addresses/domain/address_entities.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../addresses_fixtures.dart';

void main() {
  group('Wilaya', () {
    test('label : code sur 2 chiffres', () {
      expect(alger.label, '16 - Alger');
      expect(adrar.label, '01 - Adrar');
    });
  });

  group('Address', () {
    test('fullName / oneLine', () {
      final a = addr('1');
      expect(a.fullName, 'Amine Benali');
      expect(a.oneLine, '12 rue Didouche Mourad, Bab Ezzouar 16000, Alger');
    });

    test('fullName retire les espaces superflus', () {
      expect(addr('1', lastName: '').fullName, 'Amine');
    });

    test('displayPhone : format local 0XXX XX XX XX', () {
      expect(addr('1').displayPhone, '0550 12 34 56');
    });

    test('displayPhone : numéro déjà local ou de longueur inattendue', () {
      expect(addr('1', phone: '0550123456').displayPhone, '0550 12 34 56');
      expect(addr('1', phone: '+21355012').displayPhone, '055012');
    });
  });

  group('AddressDraft.toJson', () {
    test('clés snake_case, valeurs rognées', () {
      const draft = AddressDraft(
        firstName: ' Amine ',
        lastName: 'Benali ',
        phone: ' +213550123456',
        wilayaCode: 16,
        communeId: 1601,
        postcode: '16000 ',
        street: '  12 rue X ',
        isDefault: true,
      );
      expect(draft.toJson(), {
        'first_name': 'Amine',
        'last_name': 'Benali',
        'phone': '+213550123456',
        'wilaya': 16,
        'commune': 1601,
        'postcode': '16000',
        'street': '12 rue X',
        'is_default': true,
      });
    });

    test('is_default faux par défaut', () {
      const draft = AddressDraft(
        firstName: 'a',
        lastName: 'b',
        phone: 'c',
        wilayaCode: 1,
        communeId: 2,
        postcode: '00000',
        street: 's',
      );
      expect(draft.toJson()['is_default'], false);
    });
  });

  group('DeliveryMode', () {
    test('fromApi', () {
      expect(DeliveryMode.fromApi('stopdesk'), DeliveryMode.stopdesk);
      expect(DeliveryMode.fromApi('home'), DeliveryMode.home);
      expect(DeliveryMode.fromApi(null), DeliveryMode.home);
      expect(DeliveryMode.fromApi('inconnu'), DeliveryMode.home);
    });

    test('apiValue', () {
      expect(DeliveryMode.home.apiValue, 'home');
      expect(DeliveryMode.stopdesk.apiValue, 'stopdesk');
    });
  });

  group('ShippingOption.daysLabel', () {
    test('intervalle avec tiret demi-cadratin', () {
      expect(opt(DeliveryMode.home, days: '2-4').daysLabel, '2–4 jours ouvrés');
    });

    test('un seul jour : singulier', () {
      expect(opt(DeliveryMode.home, days: '1').daysLabel, '1 jour ouvré');
    });

    test('plusieurs jours fixes : pluriel', () {
      expect(opt(DeliveryMode.home, days: '3').daysLabel, '3 jours ouvrés');
    });
  });

  group('ShippingQuote.option', () {
    test('retrouve l\'option par mode', () {
      final quote = quoteOf();
      expect(quote.option(DeliveryMode.home)!.fee, 600);
      expect(quote.option(DeliveryMode.stopdesk)!.fee, 400);
    });

    test('null si absente', () {
      const quote = ShippingQuote(wilayaCode: 16, options: []);
      expect(quote.option(DeliveryMode.home), isNull);
    });
  });
}
