import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:ecomm/features/checkout/domain/checkout_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutRepository extends Mock implements CheckoutRepository {}

Map<String, dynamic> paymentJson({
  bool cod = true,
  bool bank = true,
  Map<String, dynamic>? bankDetails,
  int hours = 24,
}) => {
  'methods': [
    {
      'code': 'cod',
      'label': 'Paiement à la livraison',
      'description': 'Payez cash en espèces à la réception',
      'enabled': cod,
    },
    {
      'code': 'bank_transfer',
      'label': 'Paiement par reçu',
      'description': 'BaridiMob · CCP · Virement bancaire',
      'enabled': bank,
    },
  ],
  'bank_details':
      bankDetails ??
      {
        'bank_name': 'CPA',
        'ccp_account': '0012345',
        'rib': '00799999',
        'account_holder': 'SARL Lajouzi',
      },
  'receipt_validation_hours': hours,
};

Map<String, dynamic> previewJson({
  String? paymentMethod,
  bool free = false,
  String mode = 'home',
  Map<String, dynamic>? stopdesk,
  Map<String, dynamic>? payment,
  String couponCode = '',
  Map<String, dynamic>? coupon,
}) => {
  'items': [
    {
      'id': 'line-1',
      'product': {
        'id': 'p1',
        'name': 'T-shirt',
        'thumbnail': null,
        'category': {'id': 1, 'name': 'Homme'},
      },
      'size': 'M',
      'color': 'Noir',
      'quantity': 2,
      'unit_price': '1000.00',
      'line_total': '2000.00',
    },
  ],
  'address': {
    'id': 'addr-1',
    'full_name': 'Amine Benali',
    'phone': '+213550123456',
    'street': '12 rue Didouche',
    'commune': {'id': 1, 'name': 'Alger Centre'},
    'wilaya': {'code': 16, 'name': 'Alger'},
  },
  'delivery': {
    'mode': mode,
    'is_free': free,
    'delivery_days': '2-4',
    'stopdesk': stopdesk,
  },
  'payment_method': paymentMethod,
  'summary': {
    'item_count': 2,
    'subtotal': '2000.00',
    'shipping_fee': free ? '0.00' : '600.00',
    'tax': '0.00',
    'discount': '0.00',
    'discount_label': '',
    'coupon_code': couponCode,
    'coupon': coupon,
    'total': free ? '2000.00' : '2600.00',
    'currency': 'DZD',
  },
  'payment': payment ?? paymentJson(),
};

Map<String, dynamic> orderJson({
  String id = 'o1',
  String number = 'CMD-2026-000001',
  String status = 'received',
  String method = 'cod',
  String paymentStatus = 'pending',
  bool canCancel = true,
  bool canSubmitReceipt = false,
  Map<String, dynamic>? receipt,
  Map<String, dynamic>? bankDetails,
}) => {
  'id': id,
  'number': number,
  'status': status,
  'status_label': 'Commande reçue',
  'payment_method': method,
  'payment_status': paymentStatus,
  'total': '2600.00',
  'currency': 'DZD',
  'can_cancel': canCancel,
  'can_submit_receipt': canSubmitReceipt,
  'receipt_validation_hours': 24,
  'bank_details': bankDetails,
  'receipt': receipt,
};

const bankDetails = BankDetails(
  bankName: 'CPA',
  ccpAccount: '0012345',
  rib: '00799999',
  accountHolder: 'SARL Lajouzi',
);

PaymentOptions paymentOptions({bool cod = true, bool bank = true}) =>
    PaymentOptions(
      methods: [
        PaymentMethodOption(
          method: PaymentMethod.cod,
          label: 'Paiement à la livraison',
          description: 'Payez cash en espèces à la réception',
          enabled: cod,
        ),
        PaymentMethodOption(
          method: PaymentMethod.bankTransfer,
          label: 'Paiement par reçu',
          description: 'BaridiMob · CCP · Virement bancaire',
          enabled: bank,
        ),
      ],
      bankDetails: bankDetails,
    );

CheckoutPreview previewOf({
  PaymentOptions? payment,
  double discount = 0,
  bool free = false,
  String couponCode = '',
  String discountLabel = '',
  bool couponFreeShipping = false,
}) => CheckoutPreview(
  lines: const [
    CheckoutLine(
      productName: 'T-shirt',
      categoryName: 'Homme',
      size: 'M',
      color: 'Noir',
      quantity: 2,
      unitPrice: 1000,
      lineTotal: 2000,
    ),
  ],
  address: const CheckoutAddress(
    id: 'addr-1',
    fullName: 'Amine Benali',
    phone: '+213550123456',
    line: '12 rue Didouche, Alger Centre, Alger',
  ),
  mode: DeliveryMode.home,
  freeShipping: free,
  deliveryDays: '2-4',
  summary: CheckoutSummary(
    itemCount: 2,
    subtotal: 2000,
    shippingFee: free ? 0 : 600,
    discount: discount,
    discountLabel: discountLabel,
    couponCode: couponCode,
    couponFreeShipping: couponFreeShipping,
    total: 2600,
  ),
  payment: payment ?? paymentOptions(),
);

PlacedOrder placedOrder({
  String id = 'o1',
  PaymentMethod method = PaymentMethod.cod,
  String status = 'received',
  String paymentStatus = 'pending',
  bool canCancel = true,
  bool canSubmitReceipt = false,
  OrderReceipt? receipt,
  BankDetails? bank,
}) => PlacedOrder(
  id: id,
  number: 'CMD-2026-000001',
  status: status,
  paymentMethod: method,
  paymentStatus: paymentStatus,
  total: 2600,
  canCancel: canCancel,
  canSubmitReceipt: canSubmitReceipt,
  bankDetails: bank,
  receipt: receipt,
);

const request = CheckoutRequest(addressId: 'addr-1');
