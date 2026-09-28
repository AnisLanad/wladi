import 'package:ecomm/core/utils/media_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveMediaUrl', () {
    test('null / vide -> null', () {
      expect(resolveMediaUrl(null), isNull);
      expect(resolveMediaUrl('  '), isNull);
    });

    test('meme hote que l API -> inchange', () {
      expect(
        resolveMediaUrl(
          'http://localhost:3000/media/a.jpg',
          baseUrl: 'http://localhost:3000',
        ),
        'http://localhost:3000/media/a.jpg',
      );
    });

    test('localhost reecrit vers l hote de l emulateur Android', () {
      expect(
        resolveMediaUrl(
          'http://localhost:3000/media/products/a.jpg',
          baseUrl: 'http://10.0.2.2:3000',
        ),
        'http://10.0.2.2:3000/media/products/a.jpg',
      );
    });

    test('URL publique (S3/CDN) laissee telle quelle', () {
      const url = 'https://cdn.example.com/media/a.jpg';
      expect(resolveMediaUrl(url, baseUrl: 'http://10.0.2.2:3000'), url);
    });

    test('chemin relatif prefixe par l API', () {
      expect(
        resolveMediaUrl('/media/a.jpg', baseUrl: 'http://10.0.2.2:3000'),
        'http://10.0.2.2:3000/media/a.jpg',
      );
    });
  });
}
