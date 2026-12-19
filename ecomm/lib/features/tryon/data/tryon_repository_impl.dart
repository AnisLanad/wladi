import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/tryon_entities.dart';
import '../domain/tryon_repository.dart';
import 'tryon_json.dart';

class TryOnRepositoryImpl implements TryOnRepository {
  TryOnRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<TryOnConfig> config() async => TryOnJson.config(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.tryonConfig),
  );

  @override
  Future<TryOnResult> create({
    required List<String> productIds,
    required String mannequin,
  }) async => TryOnJson.result(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.tryon,
      data: {'product_ids': productIds, 'mannequin': mannequin},
    ),
  );

  @override
  Future<TryOnResult> result(String id) async => TryOnJson.result(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.tryonResult(id)),
  );
}

final tryOnRepositoryProvider = Provider<TryOnRepository>(
  (ref) => TryOnRepositoryImpl(ref.watch(apiClientProvider)),
);
