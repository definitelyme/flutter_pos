import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';

@injectable
class DeleteProductUsecase extends UseCase<Result, int> {
  final ProductRepository _productRepository;

  DeleteProductUsecase(this._productRepository);

  @override
  Future<Result<void>> execute(int productId) => _productRepository.deleteProduct(productId);
}
