import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';

@injectable
class UpdateProductUsecase extends UseCase<Result, ProductEntity> {
  final ProductRepository _productRepository;

  UpdateProductUsecase(this._productRepository);

  @override
  Future<Result<void>> execute(ProductEntity product) => _productRepository.updateProduct(product);
}
