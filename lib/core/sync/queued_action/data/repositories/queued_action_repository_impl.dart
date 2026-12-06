import 'dart:convert';

import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/data/export.dart';
import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/core/sync/queued_action/data/export.dart';
import 'package:flutter_pos/core/sync/queued_action/domain/export.dart';
import 'package:flutter_pos/features/account/data/export.dart';
import 'package:flutter_pos/features/products/data/export.dart';
import 'package:flutter_pos/features/transactions/data/export.dart';
import 'package:flutter_pos/utils/utils.dart';

@LazySingleton(as: QueuedActionRepository)
class QueuedActionRepositoryImpl extends QueuedActionRepository {
  final PingService pingService;
  final QueuedActionDatasource queuedActionLocalDatasource;
  final UserRemoteDatasource userRemoteDatasource;
  final TransactionRemoteDatasource transactionRemoteDatasource;
  final ProductRemoteDatasource productRemoteDatasource;

  QueuedActionRepositoryImpl({
    required this.pingService,
    required this.queuedActionLocalDatasource,
    required this.userRemoteDatasource,
    required this.transactionRemoteDatasource,
    required this.productRemoteDatasource,
  });

  @override
  Future<Result<List<QueuedActionEntity>>> getAllQueuedAction() async {
    try {
      final res = await queuedActionLocalDatasource.getAllUserQueuedAction();
      if (res.isFailure) return Result.failure(error: res.error!);

      return Result.success(data: res.data!.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<List<bool>>> executeAllQueuedActions(List<QueuedActionEntity> queues) async {
    try {
      if (queues.isEmpty) return Result.success(data: []);

      final outcomes = <bool>[];
      for (final queue in queues) {
        if (!pingService.isConnected) continue;

        final res = await executeQueuedAction(queue);
        outcomes.add(res.isSuccess);
      }

      return Result.success(data: outcomes);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<bool>> executeQueuedAction(QueuedActionEntity queue) async {
    try {
      cl(QueuedActionModel.fromEntity(queue).toJson());

      final res = await _dispatchQueuedAction(queue);
      if (res.isFailure) {
        return Result.failure(error: res.error ?? 'Unknown error');
      }

      final deleteRes = await queuedActionLocalDatasource.deleteQueuedAction(queue.id!);
      if (deleteRes.isFailure) return Result.failure(error: deleteRes.error!);

      return Result.success(data: true);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  Future<Result<void>> _dispatchQueuedAction(QueuedActionEntity queue) async {
    try {
      return switch ((queue.repository, queue.method)) {
        ('UserRepositoryImpl', 'createUser') =>
          userRemoteDatasource.createUser(UserModel.fromJson(jsonDecode(queue.param))),
        ('UserRepositoryImpl', 'updateUser') =>
          userRemoteDatasource.updateUser(UserModel.fromJson(jsonDecode(queue.param))),
        ('UserRepositoryImpl', 'deleteUser') =>
          userRemoteDatasource.deleteUser(queue.param),
        ('TransactionRepositoryImpl', 'createTransaction') =>
          transactionRemoteDatasource.createTransaction(TransactionModel.fromJson(jsonDecode(queue.param))),
        ('TransactionRepositoryImpl', 'updateTransaction') =>
          transactionRemoteDatasource.updateTransaction(TransactionModel.fromJson(jsonDecode(queue.param))),
        ('TransactionRepositoryImpl', 'deleteTransaction') =>
          transactionRemoteDatasource.deleteTransaction(int.parse(queue.param)),
        ('ProductRepositoryImpl', 'createProduct') =>
          productRemoteDatasource.createProduct(ProductModel.fromJson(jsonDecode(queue.param))),
        ('ProductRepositoryImpl', 'updateProduct') =>
          productRemoteDatasource.updateProduct(ProductModel.fromJson(jsonDecode(queue.param))),
        ('ProductRepositoryImpl', 'deleteProduct') =>
          productRemoteDatasource.deleteProduct(int.parse(queue.param)),
        _ => Future.value(Result.success(data: null)),
      };
    } catch (e) {
      return Result.failure(error: e);
    }
  }
}
