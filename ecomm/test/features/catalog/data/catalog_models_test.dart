import 'package:ecomm/features/catalog/data/models/catalog_models.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final card = {
    'id': 'uuid-1',
    'slug': 'polo',
    'name': 'Polo',
    'category': {'id': 8, 'name': 'Polos', 'slug': 'mens-polos'},
    'brand': {'id': 1, 'name': 'Lacoste', 'slug': 'lacoste'},
    'price': '3500.00',
    'compare_at_price': '3900.00',
    'discount_percent': 10,
    'image': 'http://localhost:3000/media/p.jpg',
    'thumbnail': null,
    'rating_avg': '4.50',
    'rating_count': 206,
    'sold_count': 620,
    'stock_status': 'backorder',
    'is_favorite': false,
  };

  test('ProductCard -> Product (montants, statut, miniature de repli)', () {
    final product = ProductCardModel.fromJson(card).toEntity();
    expect(product.price, 3500);
    expect(product.compareAtPrice, 3900);
    expect(product.ratingAvg, 4.5);
    expect(product.stockStatus, StockStatus.backorder);
    expect(product.hasDiscount, isTrue);
    expect(product.thumbnailUrl, isNotNull);
  });

  test('ProductDetail -> variantes, images triees, similaires', () {
    final detail = ProductDetailModel.fromJson({
      ...card,
      'category': {
        'id': 8,
        'name': 'Polos',
        'slug': 'mens-polos',
        'image': null,
        'parent': {'id': 6, 'name': "Men's", 'slug': 'mens'},
      },
      'description': 'Desc',
      'backorder_lead_time': 7,
      'images': [
        {'id': 2, 'image': '/media/b.jpg', 'thumbnail': null, 'position': 1},
        {'id': 1, 'image': '/media/a.jpg', 'thumbnail': null, 'position': 0},
      ],
      'attributes': [
        {'id': 1, 'name': 'RAM', 'value': '12 Go', 'position': 0},
      ],
      'variants': [
        {
          'id': 1,
          'options': {'size': 'M', 'color': 'Noir'},
          'sku': 'X',
          'price': null,
          'effective_price': '3500.00',
          'stock': 4,
        },
      ],
      'sizes': ['M'],
      'colors': [
        {'name': 'Noir', 'hex': '#1A1A1A'},
      ],
      'similar': [card],
    }).toEntity();

    expect(detail.summary.category?.parent?.name, "Men's");
    expect(detail.images.first.url, endsWith('/media/a.jpg'));
    expect(detail.variants.single.size, 'M');
    expect(detail.variants.single.effectivePrice, 3500);
    expect(detail.backorderLeadTime, 7);
    expect(detail.similar, hasLength(1));
  });
}
