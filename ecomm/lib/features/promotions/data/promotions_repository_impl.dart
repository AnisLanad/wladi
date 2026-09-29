import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/promotion_entities.dart';
import '../domain/promotions_repository.dart';
import 'datasources/promotions_remote_datasource.dart';

class RemotePromotionsRepository implements PromotionsRepository {
  RemotePromotionsRepository(this._remote);

  final PromotionsRemoteDataSource _remote;

  @override
  Future<OffersFeed> offers() => _remote.offers();
}

final promotionsRepositoryProvider = Provider<PromotionsRepository>(
  (ref) => RemotePromotionsRepository(
    ref.watch(promotionsRemoteDataSourceProvider),
  ),
);
