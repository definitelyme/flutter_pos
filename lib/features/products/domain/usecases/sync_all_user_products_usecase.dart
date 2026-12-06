import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';

@injectable
class SyncAllUserProductsUsecase extends UseCase<Result, String> {
  final ProductRepository _productRepository;

  SyncAllUserProductsUsecase(this._productRepository);

  @override
  Future<Result<int>> execute(String userId) => _productRepository.syncAllUserProducts(userId);
}
