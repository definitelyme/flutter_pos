import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/core/storage/domain/export.dart';
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';
import 'package:flutter_pos/features/products/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';
import 'package:flutter_pos/utils/utils.dart';

final productFormNotifierProvider = NotifierProvider.autoDispose<ProductFormNotifier, ProductFormState>(
  ProductFormNotifier.new,
);

class ProductFormNotifier extends AutoDisposeNotifier<ProductFormState> {
  GetProductUsecase get _getProduct => getIt();
  UploadProductImageUsecase get _uploadProductImage => getIt();
  CreateProductUsecase get _createProduct => getIt();
  UpdateProductUsecase get _updateProduct => getIt();
  DeleteProductUsecase get _deleteProduct => getIt();

  @override
  ProductFormState build() => const ProductFormState();

  String _requireUserId() {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) return authState.user!.id;
    throw 'Unauthenticated!';
  }

  Future<void> initProductForm(int? productId) async {
    if (productId == null) {
      state = state.copyWith(isLoaded: true);
      return;
    }

    final res = await _getProduct.execute(productId);
    if (res.isFailure) throw res.error ?? 'Failed to load data';

    final product = res.data;
    state = state.copyWith(
      imageUrl: product?.imageUrl,
      name: product?.name,
      price: product?.price,
      stock: product?.stock,
      description: product?.description,
      isLoaded: true,
    );
  }

  Future<String?> _resolveImageUrl() async {
    if (state.imageFile == null) return state.imageUrl;

    final uploadRes = await _uploadProductImage.execute(state.imageFile!.path);
    return uploadRes.data;
  }

  Future<Result<int>> createProduct() async {
    try {
      final userId = _requireUserId();
      final imageUrl = await _resolveImageUrl();
      cl('imageUrl $imageUrl');

      final product = ProductEntity(
        createdById: userId,
        name: state.name ?? '',
        imageUrl: imageUrl ?? '',
        stock: state.stock ?? 0,
        price: state.price ?? 0,
        description: state.description ?? '',
      );

      final res = await _createProduct.execute(product);
      unawaited(ref.read(productsNotifierProvider.notifier).getAllProducts());
      return res;
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  Future<Result<void>> updatedProduct(int id) async {
    try {
      final userId = _requireUserId();
      final imageUrl = await _resolveImageUrl();
      cl('imageUrl $imageUrl');

      final product = ProductEntity(
        id: id,
        createdById: userId,
        name: state.name!,
        imageUrl: imageUrl ?? '',
        stock: state.stock ?? 0,
        price: state.price ?? 0,
        description: state.description ?? '',
      );

      final res = await _updateProduct.execute(product);
      unawaited(ref.read(productsNotifierProvider.notifier).getAllProducts());
      return res;
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  Future<Result<void>> deleteProduct(int id) async {
    try {
      final res = await _deleteProduct.execute(id);
      unawaited(ref.read(productsNotifierProvider.notifier).getAllProducts());
      return res;
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  void onChangedImage(File value) => state = state.copyWith(imageFile: value);
  void onChangedName(String value) => state = state.copyWith(name: value);
  void onChangedPrice(String value) => state = state.copyWith(price: int.tryParse(value));
  void onChangedStock(String value) => state = state.copyWith(stock: int.tryParse(value));
  void onChangedDesc(String value) => state = state.copyWith(description: value);
}
