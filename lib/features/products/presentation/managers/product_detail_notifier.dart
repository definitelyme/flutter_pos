import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/features/products/domain/export.dart';
import 'package:flutter_pos/managers/export.dart';

final productDetailNotifierProvider = NotifierProvider.autoDispose<ProductDetailNotifier, ProductEntity?>(
  ProductDetailNotifier.new,
);

class ProductDetailNotifier extends AutoDisposeNotifier<ProductEntity?> {
  GetProductUsecase get _getProduct => getIt();

  @override
  ProductEntity? build() => null;

  Future<ProductEntity?> getProductDetail(int id) async {
    final res = await _getProduct.execute(id);
    if (res.isFailure) throw res.error ?? 'Failed to load data';

    state = res.data;
    return res.data;
  }
}
