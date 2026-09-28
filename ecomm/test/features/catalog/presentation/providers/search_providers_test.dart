import 'package:ecomm/core/storage/preferences.dart';
import 'package:ecomm/features/catalog/presentation/providers/search_providers.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SearchQueryNotifier (debounce 300 ms)', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      // Empêche l'auto-dispose (et donc l'annulation du timer) entre deux
      // `read` successifs, comme le ferait un widget qui observe l'état.
      container.listen(searchQueryProvider, (_, _) {});
    });

    test('ne publie la valeur qu\'apres 300 ms sans frappe', () {
      fakeAsync((async) {
        final notifier = container.read(searchQueryProvider.notifier);
        notifier.onChanged('p');
        async.elapse(const Duration(milliseconds: 100));
        notifier.onChanged('po');
        async.elapse(const Duration(milliseconds: 100));
        notifier.onChanged('pol');

        // Toujours en attente : moins de 300 ms depuis la derniere frappe.
        async.elapse(const Duration(milliseconds: 250));
        expect(container.read(searchQueryProvider), '');

        async.elapse(const Duration(milliseconds: 60));
        expect(container.read(searchQueryProvider), 'pol');
      });
    });

    test('une valeur vide efface immediatement sans attendre le debounce', () {
      fakeAsync((async) {
        final notifier = container.read(searchQueryProvider.notifier);
        notifier.onChanged('pol');
        async.elapse(const Duration(milliseconds: 300));
        expect(container.read(searchQueryProvider), 'pol');

        notifier.onChanged('   ');
        expect(container.read(searchQueryProvider), '');
      });
    });

    test('clear() annule le timer en cours et vide l\'etat', () {
      fakeAsync((async) {
        final notifier = container.read(searchQueryProvider.notifier);
        notifier.onChanged('pol');
        notifier.clear();
        async.elapse(const Duration(milliseconds: 400));

        expect(container.read(searchQueryProvider), '');
      });
    });
  });

  group('SearchHistoryNotifier', () {
    late ProviderContainer container;

    Future<ProviderContainer> build(List<String> initial) async {
      SharedPreferences.setMockInitialValues({
        'catalog.search_history': initial,
      });
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('add() place le terme en tete et persiste', () async {
      container = await build(['jean']);

      await container.read(searchHistoryProvider.notifier).add('polo');

      expect(container.read(searchHistoryProvider), ['polo', 'jean']);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('catalog.search_history'), ['polo', 'jean']);
    });

    test('add() deduplique sans tenir compte de la casse', () async {
      container = await build(['Polo', 'jean']);

      await container.read(searchHistoryProvider.notifier).add('polo');

      expect(container.read(searchHistoryProvider), ['polo', 'jean']);
    });

    test('add() ignore un terme vide', () async {
      container = await build(['jean']);

      await container.read(searchHistoryProvider.notifier).add('   ');

      expect(container.read(searchHistoryProvider), ['jean']);
    });

    test('add() plafonne l\'historique a 10 entrees', () async {
      container = await build([for (var i = 0; i < 10; i++) 'term$i']);

      await container.read(searchHistoryProvider.notifier).add('nouveau');

      final history = container.read(searchHistoryProvider);
      expect(history, hasLength(10));
      expect(history.first, 'nouveau');
      expect(history.contains('term9'), isFalse);
    });

    test('remove() retire une entree et persiste', () async {
      container = await build(['polo', 'jean']);

      await container.read(searchHistoryProvider.notifier).remove('polo');

      expect(container.read(searchHistoryProvider), ['jean']);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('catalog.search_history'), ['jean']);
    });

    test('clear() vide l\'historique et persiste', () async {
      container = await build(['polo', 'jean']);

      await container.read(searchHistoryProvider.notifier).clear();

      expect(container.read(searchHistoryProvider), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('catalog.search_history'), isEmpty);
    });
  });
}
