import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/kids_entities.dart';
import '../domain/kids_repository.dart';
import 'kids_models.dart';

class KidsRepositoryImpl implements KidsRepository {
  KidsRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Interest>> interests() async {
    final json = await _api.get<Map<String, dynamic>>(ApiEndpoints.interests);
    return KidsJson.data(json).map(KidsJson.interest).toList();
  }

  @override
  Future<List<Child>> children() async =>
      _children(await _api.get<Map<String, dynamic>>(ApiEndpoints.children));

  @override
  Future<List<Child>> saveChildren(List<Child> children) async => _children(
    await _api.put<Map<String, dynamic>>(
      ApiEndpoints.children,
      data: {'children': children.map(KidsJson.childToJson).toList()},
    ),
  );

  @override
  Future<Set<String>> myInterests() async => _slugs(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.usersMeInterests),
  );

  @override
  Future<Set<String>> saveInterests(Set<String> slugs) async => _slugs(
    await _api.put<Map<String, dynamic>>(
      ApiEndpoints.usersMeInterests,
      data: {'interests': slugs.toList()},
    ),
  );

  List<Child> _children(Map<String, dynamic> json) =>
      KidsJson.data(json).map(KidsJson.child).whereType<Child>().toList();

  Set<String> _slugs(Map<String, dynamic> json) =>
      KidsJson.data(json).map((e) => e['slug'] as String).toSet();
}

final kidsRepositoryProvider = Provider<KidsRepository>(
  (ref) => KidsRepositoryImpl(ref.watch(apiClientProvider)),
);
