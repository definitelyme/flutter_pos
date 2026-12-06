import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';
import 'package:flutter_pos/features/products/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';

final productsNotifierProvider = NotifierProvider<ProductsNotifier, ProductsState>(
  ProductsNotifier.new,
);

class ProductsNotifier extends Notifier<ProductsState> {
  GetUserProductsUsecase get _getUserProducts => getIt();

  @override
  ProductsState build() => const ProductsState();

  String _requireUserId() {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) return authState.user!.id;
    throw 'Unauthenticated!';
  }

  void resetProducts() {
    state = const ProductsState();
  }

  Future<void> getAllProducts({int? offset, String? contains}) async {
    final userId = _requireUserId();
    if (offset != null) {
      state = state.copyWith(isLoadingMore: true);
    }

    final params = BaseParams(
      param: userId,
      offset: offset,
      contains: contains,
    );

    final res = await _getUserProducts.execute(params);
    if (res.isFailure) {
      state = state.copyWith(isLoadingMore: false);
      throw Exception(res.error?.toString() ?? 'Failed to load data');
    }

    final incoming = res.data ?? [];
    final updated = offset == null ? incoming : [...?state.allProducts, ...incoming];
    state = state.copyWith(allProducts: updated, isLoadingMore: false);
  }
}
