import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/promotions_repository_impl.dart';
import '../../domain/promotion_entities.dart';

/// Écran « Offres » (public).
final offersProvider = FutureProvider.autoDispose<OffersFeed>(
  (ref) => ref.watch(promotionsRepositoryProvider).offers(),
);
