import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/domain/orders_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

Map<String, dynamic> summaryJson({
  String id = 'o1',
  String number = 'CMD-2026-000001',
  String status = 'received',
  String total = '2600.00',
  int itemCount = 2,
  List<String> names = const ['Tee', 'Jean'],
}) => {
  'id': id,
  'number': number,
  'status': status,
  'total': total,
  'currency': 'DZD',
  'item_count': itemCount,
  'created_at': '2026-09-01T10:00:00Z',
  'thumbnail': null,
  'item_names': names,
  'tracking_number': '',
};

Map<String, dynamic> pageJson({
  List<Map<String, dynamic>>? rows,
  int page = 1,
  int total = 1,
  Map<String, int>? counts,
}) => {
  'data': rows ?? [summaryJson()],
  'meta': {
    'page': page,
    'limit': 20,
    'total': total,
    'counts': counts ?? {'in_progress': 2, 'completed': 1, 'cancelled': 0},
  },
};

Map<String, dynamic> detailJson({
  String status = 'received',
  bool awaitingCall = true,
  String? callbackAt,
  String trackingNumber = '',
  String? trackingUrl,
  String carrierStatus = '',
  bool canCancel = true,
  bool canReview = false,
  bool canReorder = false,
  bool canSubmitReceipt = false,
  String cancelReasonLabel = '',
  List<Map<String, dynamic>>? timeline,
}) => {
  'id': 'o1',
  'number': 'CMD-2026-000001',
  'status': status,
  'status_label': 'Commande reçue',
  'created_at': '2026-09-01T10:00:00Z',
  'payment_method_label': 'Paiement à la livraison',
  'payment_status': 'pending',
  'subtotal': '2000.00',
  'shipping_fee': '600.00',
  'discount': '0.00',
  'total': '2600.00',
  'currency': 'DZD',
  'items': [
    {
      'product_id': 'p1',
      'product_slug': 'tee-coton',
      'name': 'Tee coton',
      'category': 'Hauts',
      'image': null,
      'size': 'M',
      'color': 'Noir',
      'quantity': 2,
      'unit_price': '1000.00',
      'line_total': '2000.00',
      'review_status': null,
      'can_review': true,
    },
  ],
  'shipping': {
    'first_name': 'Amine',
    'last_name': 'Benali',
    'phone': '+213550123456',
    'street': '12 rue Didouche',
    'commune': {'id': 1, 'name': 'Alger Centre'},
    'wilaya': {'code': 16, 'name': 'Alger'},
    'mode_label': 'À domicile',
    'stopdesk': null,
  },
  'timeline':
      timeline ??
      [
        {
          'status': 'received',
          'label': 'x',
          'at': '2026-09-01T10:00:00Z',
          'done': true,
        },
        {'status': 'confirmed', 'label': 'x', 'at': null, 'done': false},
        {'status': 'shipped', 'label': 'x', 'at': null, 'done': false},
      ],
  'tracking_number': trackingNumber,
  'tracking_url': trackingUrl,
  'carrier_status': carrierStatus,
  'awaiting_call': awaitingCall,
  'callback_at': callbackAt,
  'can_cancel': canCancel,
  'can_reorder': canReorder,
  'can_review': canReview,
  'can_submit_receipt': canSubmitReceipt,
  'cancel_reason_label': cancelReasonLabel,
};

OrderSummary summary(String id, {OrderStatus status = OrderStatus.received}) =>
    OrderSummary(
      id: id,
      number: 'CMD-$id',
      status: status,
      total: 1000,
      itemCount: 1,
      createdAt: DateTime.utc(2026, 9, 1),
      itemNames: const ['Tee'],
    );

OrderPage pageOf(
  List<String> ids, {
  int page = 1,
  int? total,
  Map<OrdersTab, int> counts = const {},
}) => OrderPage(
  items: [for (final id in ids) summary(id)],
  page: page,
  total: total ?? ids.length,
  counts: counts,
);
