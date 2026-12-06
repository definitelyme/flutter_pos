import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';

import 'package:flutter_pos/core/data/export.dart';
import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/data/export.dart';
import 'package:flutter_pos/features/products/data/export.dart';
import 'package:flutter_pos/features/transactions/data/export.dart';

@LazySingleton(as: TransactionLocalDatasource)
class TransactionLocalDatasourceImpl implements TransactionLocalDatasource {
  final DatabaseService _databaseService;

  TransactionLocalDatasourceImpl(this._databaseService);

  @override
  Future<Result<int>> createTransaction(TransactionModel transaction) async {
    try {
      final transactionId = await _databaseService.database.transaction((trx) async {
        await trx.insert(
          DatabaseConfig.transactionTableName,
          transaction.toJson()
            ..remove('orderedProducts')
            ..remove('createdBy'),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        final orderedProducts = transaction.orderedProducts;
        if (orderedProducts != null && orderedProducts.isNotEmpty) {
          final batch = trx.batch();

          for (final orderedProduct in orderedProducts) {
            orderedProduct.transactionId = transaction.id;

            batch.insert(
              DatabaseConfig.orderedProductTableName,
              orderedProduct.toJson(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );

            await _adjustProductStock(
              trx: trx,
              batch: batch,
              productId: orderedProduct.productId,
              quantityDelta: orderedProduct.quantity,
            );
          }

          await batch.commit(noResult: true);
        }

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
      await _databaseService.database.transaction((trx) async {
        await trx.update(
          DatabaseConfig.transactionTableName,
          transaction.toJson()
            ..remove('orderedProducts')
            ..remove('createdBy'),
          where: 'id = ?',
          whereArgs: [transaction.id],
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        final orderedProducts = transaction.orderedProducts;
        if (orderedProducts != null && orderedProducts.isNotEmpty) {
          final batch = trx.batch();

          for (final orderedProduct in orderedProducts) {
            batch.update(
              DatabaseConfig.orderedProductTableName,
              orderedProduct.toJson(),
              where: 'id = ?',
              whereArgs: [orderedProduct.id],
            );

            await _adjustProductStock(
              trx: trx,
              batch: batch,
              productId: orderedProduct.productId,
              quantityDelta: orderedProduct.quantity,
            );
          }

          await batch.commit(noResult: true);
        }
      });

      return Result.success(data: null);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<void>> deleteTransaction(int id) async {
    try {
      await _databaseService.database.transaction((trx) async {
        final orderedRows = await trx.query(
          DatabaseConfig.orderedProductTableName,
          where: 'transactionId = ?',
          whereArgs: [id],
        );

        for (final row in orderedRows) {
          final orderedProduct = OrderedProductModel.fromJson(row);
          final productRows = await trx.query(
            DatabaseConfig.productTableName,
            where: 'id = ?',
            whereArgs: [orderedProduct.productId],
          );

          if (productRows.isNotEmpty) {
            final product = ProductModel.fromJson(productRows.first);
            await trx.update(
              DatabaseConfig.productTableName,
              {
                'stock': product.stock + orderedProduct.quantity,
                'sold': product.sold - orderedProduct.quantity,
              },
              where: 'id = ?',
              whereArgs: [orderedProduct.productId],
            );
          }
        }

        await trx.delete(
          DatabaseConfig.orderedProductTableName,
          where: 'transactionId = ?',
          whereArgs: [id],
        );

        await trx.delete(
          DatabaseConfig.transactionTableName,
          where: 'id = ?',
          whereArgs: [id],
        );
      });

      return Result.success(data: null);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<TransactionModel?>> getTransaction(int id) async {
    try {
      final transaction = await _databaseService.database.transaction((trx) async {
        final rows = await trx.query(
          DatabaseConfig.transactionTableName,
          where: 'id = ?',
          whereArgs: [id],
        );

        if (rows.isEmpty) return null;

        final transaction = TransactionModel.fromJson(rows.first);
        await _hydrateTransactionRelations(trx, transaction);
        return transaction;
      });

      return Result.success(data: transaction);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<List<TransactionModel>>> getAllUserTransactions(String userId) async {
    try {
      final transactions = await _databaseService.database.transaction((trx) async {
        final rows = await trx.query(
          DatabaseConfig.transactionTableName,
          where: 'createdById = ?',
          whereArgs: [userId],
          orderBy: 'createdAt DESC',
        );

        final transactions = rows.map(TransactionModel.fromJson).toList();
        for (final transaction in transactions) {
          await _hydrateTransactionRelations(trx, transaction);
        }

        return transactions;
      });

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
      final transactions = await _databaseService.database.transaction((trx) async {
        final rows = await trx.query(
          DatabaseConfig.transactionTableName,
          where: 'createdById = ? AND id LIKE ?',
          whereArgs: [userId, "%${contains ?? ''}%"],
          orderBy: '$orderBy $sortBy',
          limit: limit,
          offset: offset,
        );

        final transactions = rows.map(TransactionModel.fromJson).toList();
        for (final transaction in transactions) {
          await _hydrateTransactionRelations(trx, transaction);
        }

        return transactions;
      });

      return Result.success(data: transactions);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  Future<void> _adjustProductStock({
    required Transaction trx,
    required Batch batch,
    required int productId,
    required int quantityDelta,
  }) async {
    final productRows = await trx.query(
      DatabaseConfig.productTableName,
      where: 'id = ?',
      whereArgs: [productId],
    );

    if (productRows.isEmpty) return;

    final product = ProductModel.fromJson(productRows.first);
    batch.update(
      DatabaseConfig.productTableName,
      {
        'stock': product.stock - quantityDelta,
        'sold': product.sold + quantityDelta,
      },
      where: 'id = ?',
      whereArgs: [product.id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _hydrateTransactionRelations(Transaction trx, TransactionModel transaction) async {
    final orderedRows = await trx.query(
      DatabaseConfig.orderedProductTableName,
      where: 'transactionId = ?',
      whereArgs: [transaction.id],
    );
    transaction.orderedProducts = orderedRows.map(OrderedProductModel.fromJson).toList();

    final createdById = transaction.createdById;
    if (createdById == null || createdById.isEmpty) {
      transaction.createdBy = null;
      return;
    }

    final userRows = await trx.query(
      DatabaseConfig.userTableName,
      where: 'id = ?',
      whereArgs: [createdById],
    );
    transaction.createdBy = userRows.isNotEmpty ? UserModel.fromJson(userRows.first) : null;
  }
}
