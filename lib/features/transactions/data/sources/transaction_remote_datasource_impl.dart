import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/data/export.dart';
import 'package:flutter_pos/features/products/data/export.dart';
import 'package:flutter_pos/features/transactions/data/export.dart';

@LazySingleton(as: TransactionRemoteDatasource)
class TransactionRemoteDatasourceImpl implements TransactionRemoteDatasource {
  final FirebaseFirestore _firebaseFirestore;

  TransactionRemoteDatasourceImpl(this._firebaseFirestore);

  @override
  Future<Result<int>> createTransaction(TransactionModel transaction) async {
    try {
      final transactionId = await _firebaseFirestore.runTransaction((trx) async {
        final products = <ProductModel>[];
        final orderedProducts = transaction.orderedProducts;

        if (orderedProducts != null && orderedProducts.isNotEmpty) {
          for (final orderedProduct in orderedProducts) {
            final productRef = _firebaseFirestore.collection('Product').doc('${orderedProduct.productId}');
            final rawProduct = await trx.get(productRef);
            if (rawProduct.data() != null) {
              products.add(ProductModel.fromJson(rawProduct.data()!));
            }
          }

          for (final orderedProduct in orderedProducts) {
            orderedProduct.transactionId = transaction.id;
            final orderedRef = _firebaseFirestore.collection('OrderedProduct').doc('${orderedProduct.id}');
            trx.set(orderedRef, orderedProduct.toJson());

            final product = products.where((p) => p.id == orderedProduct.productId).firstOrNull;
            if (product == null) continue;

            final productRef = _firebaseFirestore.collection('Product').doc('${product.id}');
            trx.update(productRef, {
              'stock': product.stock - orderedProduct.quantity,
              'sold': product.sold + orderedProduct.quantity,
            });
          }
        }

        final transactionRef = _firebaseFirestore.collection('Transaction').doc('${transaction.id}');
        trx.set(
          transactionRef,
          transaction.toJson()..remove('orderedProducts'),
        );

        return transaction.id;
      });

      return Result.success(data: transactionId);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<void>> updateTransaction(TransactionModel transaction) async {
    try {
      await _firebaseFirestore.runTransaction((trx) async {
        final orderedProducts = transaction.orderedProducts;

        if (orderedProducts != null && orderedProducts.isNotEmpty) {
          for (final orderedProduct in orderedProducts) {
            final productRef = _firebaseFirestore.collection('Product').doc('${orderedProduct.productId}');
            await trx.get(productRef);
          }

          for (final orderedProduct in orderedProducts) {
            final orderedRef = _firebaseFirestore.collection('OrderedProduct').doc('${orderedProduct.id}');
            trx.update(orderedRef, orderedProduct.toJson());
          }
        }

        final transactionRef = _firebaseFirestore.collection('Transaction').doc('${transaction.id}');
        trx.update(
          transactionRef,
          transaction.toJson()..remove('orderedProducts'),
        );
      });

      return Result.success(data: null);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<void>> deleteTransaction(int id) async {
    try {
      final orderedQuery = await _firebaseFirestore
          .collection('OrderedProduct')
          .where('transactionId', isEqualTo: id)
          .get();

      final orderedProducts = orderedQuery.docs.map((e) => OrderedProductModel.fromJson(e.data())).toList();

      await _firebaseFirestore.runTransaction((trx) async {
        final products = <ProductModel>[];

        for (final orderedProduct in orderedProducts) {
          final productRef = _firebaseFirestore.collection('Product').doc('${orderedProduct.productId}');
          final productDoc = await trx.get(productRef);
          if (productDoc.data() != null) {
            products.add(ProductModel.fromJson(productDoc.data()!));
          }
        }

        for (final orderedProduct in orderedProducts) {
          final product = products.where((e) => e.id == orderedProduct.productId).firstOrNull;
          if (product != null) {
            final productRef = _firebaseFirestore.collection('Product').doc('${orderedProduct.productId}');
            trx.update(productRef, {
              'stock': product.stock + orderedProduct.quantity,
              'sold': product.sold - orderedProduct.quantity,
            });
          }

          final orderedRef = _firebaseFirestore.collection('OrderedProduct').doc('${orderedProduct.id}');
          trx.delete(orderedRef);
        }

        final transactionRef = _firebaseFirestore.collection('Transaction').doc('$id');
        trx.delete(transactionRef);
      });

      return Result.success(data: null);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<TransactionModel?>> getTransaction(int id) async {
    try {
      final rawTransaction = await _firebaseFirestore.collection('Transaction').doc('$id').get();
      if (rawTransaction.data() == null) return Result.success(data: null);

      final transaction = TransactionModel.fromJson(rawTransaction.data()!);

      final orderedQuery = await _firebaseFirestore
          .collection('OrderedProduct')
          .where('transactionId', isEqualTo: id)
          .get();
      transaction.orderedProducts = orderedQuery.docs.map((e) => OrderedProductModel.fromJson(e.data())).toList();

      transaction.createdBy = await _fetchUserOrNull(transaction.createdById);

      return Result.success(data: transaction);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<List<TransactionModel>>> getAllUserTransactions(String userId) async {
    try {
      final rawTransactions = await _firebaseFirestore
          .collection('Transaction')
          .where('createdById', isEqualTo: userId)
          .get();

      final transactions = rawTransactions.docs.map((e) => TransactionModel.fromJson(e.data())).toList();
      await _hydrateTransactions(transactions, userId: userId);

      return Result.success(data: transactions);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<List<TransactionModel>>> getUserTransactions(
    String userId, {
    String orderBy = 'createdAt',
    String sortBy = 'DESC',
    int limit = 10,
    int? offset,
    String? contains,
  }) async {
    try {
      var query = _firebaseFirestore
          .collection('Transaction')
          .where('createdById', isEqualTo: userId)
          .where('id', arrayContains: contains)
          .orderBy(orderBy, descending: sortBy == 'DESC')
          .limit(limit);

      if (offset != null) {
        final previousPage = await _firebaseFirestore
            .collection('Transaction')
            .where('createdById', isEqualTo: userId)
            .orderBy(orderBy, descending: sortBy == 'DESC')
            .limit(offset)
            .get();

        final lastSnapshot = previousPage.docs.lastOrNull;
        if (lastSnapshot == null) {
          return Result.success(data: []);
        }

        query = query.startAfterDocument(lastSnapshot);
      }

      final rawTransactions = await query.get();
      final transactions = rawTransactions.docs.map((e) => TransactionModel.fromJson(e.data())).toList();
      await _hydrateTransactions(transactions, userId: userId);

      return Result.success(data: transactions);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  Future<UserModel?> _fetchUserOrNull(String? userId) async {
    if (userId == null || userId.isEmpty) return null;

    final rawUser = await _firebaseFirestore.collection('User').doc(userId).get();
    final data = rawUser.data();
    return data != null ? UserModel.fromJson(data) : null;
  }

  Future<void> _hydrateTransactions(
    List<TransactionModel> transactions, {
    required String userId,
  }) async {
    if (transactions.isEmpty) return;

    final user = await _fetchUserOrNull(userId);

    for (final transaction in transactions) {
      final orderedQuery = await _firebaseFirestore
          .collection('OrderedProduct')
          .where('transactionId', isEqualTo: transaction.id)
          .get();

      transaction.orderedProducts = orderedQuery.docs.map((e) => OrderedProductModel.fromJson(e.data())).toList();
      transaction.createdBy = user;
    }
  }
}
