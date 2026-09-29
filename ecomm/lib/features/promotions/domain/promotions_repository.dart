import 'promotion_entities.dart';

abstract interface class PromotionsRepository {
  /// Promotions en cours et codes promo publics.
  Future<OffersFeed> offers();
}
