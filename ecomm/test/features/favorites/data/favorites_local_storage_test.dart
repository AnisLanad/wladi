import 'package:ecomm/features/favorites/data/favorites_local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late FavoritesLocalStorage storage;

  Future<void> init([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    prefs = await SharedPreferences.getInstance();
    storage = FavoritesLocalStorage(prefs);
  }

  test('read sur stockage vide renvoie une liste modifiable', () async {
    await init();

    final ids = storage.read();

    expect(ids, isEmpty);
    expect(() => ids.add('x'), returnsNormally);
  });

  test('add sur stockage vide fonctionne (regression const [])', () async {
    await init();

    await storage.add('p1');

    expect(storage.read(), ['p1']);
  });

  test('add place le plus recent en tete et dedoublonne', () async {
    await init();

    await storage.add('p1');
    await storage.add('p2');
    await storage.add('p1');

    expect(storage.read(), ['p1', 'p2']);
  });

  test('remove retire un id, sans erreur si absent', () async {
    await init({
      FavoritesLocalStorage.key: ['p2', 'p1'],
    });

    await storage.remove('p1');
    await storage.remove('inconnu');

    expect(storage.read(), ['p2']);
  });

  test('remove sur stockage vide ne plante pas', () async {
    await init();
    await storage.remove('p1');
    expect(storage.read(), isEmpty);
  });

  test('clear vide le stockage', () async {
    await init({
      FavoritesLocalStorage.key: ['p1'],
    });

    await storage.clear();

    expect(storage.read(), isEmpty);
    expect(prefs.containsKey(FavoritesLocalStorage.key), isFalse);
  });

  test('plafond de 200 entrees : les plus anciennes sont evincees', () async {
    await init({
      FavoritesLocalStorage.key: [
        for (var i = 0; i < FavoritesLocalStorage.maxEntries; i++) 'old$i',
      ],
    });

    await storage.add('new');

    final ids = storage.read();
    expect(FavoritesLocalStorage.maxEntries, 200);
    expect(ids, hasLength(200));
    expect(ids.first, 'new');
    expect(ids.contains('old199'), isFalse);
    expect(ids.last, 'old198');
  });
}
