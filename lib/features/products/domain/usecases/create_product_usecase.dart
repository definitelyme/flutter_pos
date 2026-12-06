import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';

@injectable
class CreateProductUsecase extends UseCase<Result, ProductEntity> {
  final ProductRepository _productRepository;

  CreateProductUsecase(this._productRepository);

  @override
  Future<Result<int>> execute(ProductEntity product) => _productRepository.createProduct(product);
}
