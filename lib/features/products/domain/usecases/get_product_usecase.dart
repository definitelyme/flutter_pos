import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';

@injectable
class GetProductUsecase extends UseCase<Result, int> {
  final ProductRepository _productRepository;

  GetProductUsecase(this._productRepository);

  @override
  Future<Result<ProductEntity?>> execute(int productId) => _productRepository.getProduct(productId);
}
