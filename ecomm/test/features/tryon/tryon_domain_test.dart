import 'package:ecomm/features/tryon/data/tryon_json.dart';
import 'package:ecomm/features/tryon/domain/tryon_entities.dart';
import 'package:ecomm/features/tryon/domain/tryon_selection.dart';
import 'package:flutter_test/flutter_test.dart';

TryOnCandidate _c(String id, TryOnSlot slot) =>
    TryOnCandidate(productId: id, name: 'Produit $id', slot: slot);

void main() {
  group('TryOnSlot', () {
    test('fromCode : codes API, inconnu -> null', () {
      expect(TryOnSlot.fromCode('top'), TryOnSlot.top);
      expect(TryOnSlot.fromCode('full_body'), TryOnSlot.fullBody);
      expect(TryOnSlot.fromCode('outerwear'), TryOnSlot.outerwear);
      expect(TryOnSlot.fromCode('hat'), isNull);
      expect(TryOnSlot.fromCode(null), isNull);
    });

    test('conflictsWith : même type', () {
      for (final slot in TryOnSlot.values) {
        expect(slot.conflictsWith(slot), isTrue, reason: slot.code);
      }
    });

    test('conflictsWith : tenue complète vs haut / bas (symétrique)', () {
      expect(TryOnSlot.fullBody.conflictsWith(TryOnSlot.top), isTrue);
      expect(TryOnSlot.fullBody.conflictsWith(TryOnSlot.bottom), isTrue);
      expect(TryOnSlot.top.conflictsWith(TryOnSlot.fullBody), isTrue);
      expect(TryOnSlot.bottom.conflictsWith(TryOnSlot.fullBody), isTrue);
    });

    test('conflictsWith : pièces compatibles', () {
      expect(TryOnSlot.top.conflictsWith(TryOnSlot.bottom), isFalse);
      expect(TryOnSlot.fullBody.conflictsWith(TryOnSlot.outerwear), isFalse);
      expect(TryOnSlot.fullBody.conflictsWith(TryOnSlot.shoes), isFalse);
      expect(TryOnSlot.outerwear.conflictsWith(TryOnSlot.shoes), isFalse);
    });
  });

  group('TryOnSelection', () {
    test('toggle : ajoute puis retire', () {
      final added = TryOnSelection.toggle({}, _c('a', TryOnSlot.top));
      expect(added, {'a': TryOnSlot.top});
      final removed = TryOnSelection.toggle(added, _c('a', TryOnSlot.top));
      expect(removed, isEmpty);
    });

    test('toggle : ne modifie pas la map d\'origine', () {
      final current = {'a': TryOnSlot.top};
      TryOnSelection.toggle(current, _c('b', TryOnSlot.bottom));
      TryOnSelection.toggle(current, _c('a', TryOnSlot.top));
      expect(current, {'a': TryOnSlot.top});
    });

    test('toggle : un article du même type remplace le précédent', () {
      final next = TryOnSelection.toggle({
        'a': TryOnSlot.top,
        'b': TryOnSlot.bottom,
      }, _c('c', TryOnSlot.top));
      expect(next, {'b': TryOnSlot.bottom, 'c': TryOnSlot.top});
    });

    test('toggle : une robe retire le haut et le bas', () {
      final next = TryOnSelection.toggle({
        'a': TryOnSlot.top,
        'b': TryOnSlot.bottom,
        'v': TryOnSlot.outerwear,
      }, _c('r', TryOnSlot.fullBody));
      expect(next, {'v': TryOnSlot.outerwear, 'r': TryOnSlot.fullBody});
    });

    test('toggle : un haut retire la robe', () {
      final next = TryOnSelection.toggle({
        'r': TryOnSlot.fullBody,
        's': TryOnSlot.shoes,
      }, _c('a', TryOnSlot.top));
      expect(next, {'s': TryOnSlot.shoes, 'a': TryOnSlot.top});
    });

    test('toggle : maximum atteint -> sélection inchangée', () {
      final current = {
        'a': TryOnSlot.top,
        'b': TryOnSlot.bottom,
        'c': TryOnSlot.outerwear,
        'd': TryOnSlot.shoes,
      };
      expect(
        TryOnSelection.toggle(current, _c('e', TryOnSlot.fullBody)),
        {'c': TryOnSlot.outerwear, 'd': TryOnSlot.shoes, 'e': TryOnSlot.fullBody},
        reason: 'la robe retire 2 pièces : place libérée',
      );
      expect(
        TryOnSelection.toggle(
          {'a': TryOnSlot.top, 'b': TryOnSlot.outerwear},
          _c('s', TryOnSlot.shoes),
          maxItems: 2,
        ),
        {'a': TryOnSlot.top, 'b': TryOnSlot.outerwear},
      );
    });

    test('initial : le premier l\'emporte en cas d\'incompatibilité', () {
      final selection = TryOnSelection.initial([
        _c('r', TryOnSlot.fullBody),
        _c('a', TryOnSlot.top),
        _c('s', TryOnSlot.shoes),
        _c('a2', TryOnSlot.top),
      ]);
      expect(selection, {'r': TryOnSlot.fullBody, 's': TryOnSlot.shoes});
    });

    test('initial : plafonné à maxItems, vide -> vide', () {
      final candidates = [
        _c('a', TryOnSlot.top),
        _c('b', TryOnSlot.bottom),
        _c('c', TryOnSlot.outerwear),
      ];
      expect(TryOnSelection.initial(candidates, maxItems: 2).keys, ['a', 'b']);
      expect(TryOnSelection.initial(const []), isEmpty);
    });

    test('key : indépendante de l\'ordre, dépend du mannequin', () {
      expect(
        TryOnSelection.key('6-9', ['b', 'a']),
        TryOnSelection.key('6-9', ['a', 'b']),
      );
      expect(
        TryOnSelection.key('6-9', ['a']),
        isNot(TryOnSelection.key('3-5', ['a'])),
      );
      expect(TryOnSelection.key('6-9', ['a', 'b']), '6-9|a,b');
    });
  });

  group('TryOnStatus', () {
    test('fromApi et isFinal', () {
      expect(TryOnStatus.fromApi('pending'), TryOnStatus.pending);
      expect(TryOnStatus.fromApi('processing'), TryOnStatus.processing);
      expect(TryOnStatus.fromApi('succeeded'), TryOnStatus.succeeded);
      expect(TryOnStatus.fromApi('failed'), TryOnStatus.failed);
      expect(TryOnStatus.fromApi('???'), TryOnStatus.pending);
      expect(TryOnStatus.fromApi(null), TryOnStatus.pending);
      expect(TryOnStatus.succeeded.isFinal, isTrue);
      expect(TryOnStatus.failed.isFinal, isTrue);
      expect(TryOnStatus.pending.isFinal, isFalse);
      expect(TryOnStatus.processing.isFinal, isFalse);
    });
  });

  group('TryOnJson', () {
    test('config : connecté, mannequins et quota', () {
      final config = TryOnJson.config({
        'enabled': true,
        'max_items': 4,
        'slots': ['top'],
        'mannequins': [
          {
            'age_range': '3-5',
            'label': '3–5 ans',
            'image_url': 'https://cdn.example.com/m/3-5.jpg',
          },
          {'age_range': '6-9', 'label': '6–9 ans', 'image_url': '/static/6-9.jpg'},
        ],
        'default_mannequin': '3-5',
        'quota': {
          'limit': 5,
          'used': 2,
          'remaining': 3,
          'resets_at': '2026-12-20T00:00:00+01:00',
        },
      });
      expect(config.enabled, isTrue);
      expect(config.maxItems, 4);
      expect(config.defaultMannequin, '3-5');
      expect(config.mannequins.map((m) => m.ageRange), ['3-5', '6-9']);
      expect(config.mannequins.first.imageUrl, 'https://cdn.example.com/m/3-5.jpg');
      // Chemin relatif résolu sur la base de l'API.
      expect(config.mannequins.last.imageUrl, endsWith('/static/6-9.jpg'));
      expect(config.mannequins.last.imageUrl, startsWith('http'));
      expect(config.quota, isNotNull);
      expect(config.quota!.limit, 5);
      expect(config.quota!.used, 2);
      expect(config.quota!.remaining, 3);
      expect(config.quota!.resetsAt, isNotNull);
      expect(config.mannequin('6-9')!.label, '6–9 ans');
      expect(config.mannequin('99'), isNull);
    });

    test('config : invité (quota null) et valeurs par défaut', () {
      final config = TryOnJson.config({'enabled': false, 'quota': null});
      expect(config.enabled, isFalse);
      expect(config.quota, isNull);
      expect(config.maxItems, 4);
      expect(config.defaultMannequin, '6-9');
      expect(config.mannequins, isEmpty);
    });

    test('mannequin : libellé absent -> tranche d\'âge', () {
      final m = TryOnJson.mannequin({'age_range': '0-2'});
      expect(m.label, '0-2');
      expect(m.imageUrl, isNull);
    });

    test('result : rendu réussi avec ids produits et quota', () {
      final result = TryOnJson.result({
        'id': 'r1',
        'status': 'succeeded',
        'image_url': 'https://cdn.example.com/r1.webp',
        'mannequin': '6-9',
        'items': [
          {'product_id': 'p1', 'name': 'A', 'slot': 'top'},
          {'product_id': 'p2', 'name': 'B', 'slot': 'bottom'},
        ],
        'error': null,
        'quota': {'limit': 5, 'used': 1, 'remaining': 4},
      });
      expect(result.id, 'r1');
      expect(result.status, TryOnStatus.succeeded);
      expect(result.imageUrl, 'https://cdn.example.com/r1.webp');
      expect(result.productIds, ['p1', 'p2']);
      expect(result.errorCode, isNull);
      expect(result.quota!.remaining, 4);
      expect(result.quota!.resetsAt, isNull);
    });

    test('result : en échec avec erreur', () {
      final result = TryOnJson.result({
        'id': 'r2',
        'status': 'failed',
        'image_url': null,
        'mannequin': '3-5',
        'items': [],
        'error': {'code': 'TRYON_REJECTED', 'message': 'Photos refusées'},
      });
      expect(result.status, TryOnStatus.failed);
      expect(result.imageUrl, isNull);
      expect(result.errorCode, 'TRYON_REJECTED');
      expect(result.errorMessage, 'Photos refusées');
      expect(result.productIds, isEmpty);
      expect(result.quota, isNull);
    });

    test('result : pending, items absents', () {
      final result = TryOnJson.result({'id': 'r3', 'status': 'pending'});
      expect(result.status, TryOnStatus.pending);
      expect(result.mannequin, '');
      expect(result.productIds, isEmpty);
    });

    test('result : reported true / absent / non booléen', () {
      TryOnResult parse(Object? reported) => TryOnJson.result({
        'id': 'r',
        'status': 'succeeded',
        'reported': ?reported,
      });
      expect(parse(true).reported, isTrue);
      expect(parse(false).reported, isFalse);
      expect(parse(null).reported, isFalse);
      expect(parse('true').reported, isFalse);
    });

    test('quota : non-Map -> null', () {
      expect(TryOnJson.quota(null), isNull);
      expect(TryOnJson.quota('x'), isNull);
      expect(TryOnJson.quota(<String, dynamic>{})!.limit, 0);
    });
  });

  group('TryOnReportReason', () {
    test('4 motifs avec les codes de l\'API', () {
      expect(TryOnReportReason.values.map((r) => r.code), [
        'inappropriate',
        'distorted',
        'inaccurate',
        'other',
      ]);
    });

    test('libellés non vides et distincts', () {
      final labels = TryOnReportReason.values.map((r) => r.label).toSet();
      expect(labels, hasLength(4));
      expect(labels.every((l) => l.isNotEmpty), isTrue);
    });

    test('TryOnResult.reported : faux par défaut, copyWith', () {
      const result = TryOnResult(id: 'r', status: TryOnStatus.succeeded, mannequin: '6-9');
      expect(result.reported, isFalse);
      expect(result.copyWith(reported: true).reported, isTrue);
      expect(result.copyWith(reported: true), isNot(result));
    });
  });
}
