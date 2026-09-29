import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/promotion_entities.dart';
import '../models/promotion_models.dart';

/// Appels HTTP des promotions (lèvent une `Failure`).
class PromotionsRemoteDataSource {
  PromotionsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<OffersFeed> offers() async => offersFeedFromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.promotions),
  );
}

final promotionsRemoteDataSourceProvider = Provider<PromotionsRemoteDataSource>(
  (ref) => PromotionsRemoteDataSource(ref.watch(apiClientProvider)),
);
