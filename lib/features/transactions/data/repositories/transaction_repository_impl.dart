import 'dart:convert';

import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/constants/export.dart';
import 'package:flutter_pos/core/data/export.dart';
import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/core/sync/queued_action/data/export.dart';
import 'package:flutter_pos/features/transactions/data/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';

@LazySingleton(as: TransactionRepository)
class TransactionRepositoryImpl extends TransactionRepository {
  final PingService pingService;
  final TransactionLocalDatasource transactionLocalDatasource;
  final TransactionRemoteDatasource transactionRemoteDatasource;
  final QueuedActionDatasource queuedActionLocalDatasource;

  TransactionRepositoryImpl({
    required this.pingService,
    required this.transactionLocalDatasource,
    required this.transactionRemoteDatasource,
    required this.queuedActionLocalDatasource,
  });

  @override
  Future<Result<int>> syncAllUserTransactions(String userId) async {
    try {
      if (!pingService.isConnected) return Result.success(data: 0);

      final local = await transactionLocalDatasource.getAllUserTransactions(userId);
      if (local.isFailure) return Result.failure(error: local.error!);

      final remote = await transactionRemoteDatasource.getAllUserTransactions(userId);
      if (remote.isFailure) return Result.failure(error: remote.error!);

      final counts = await syncTransactions(local.data!, remote.data!);
      return Result.success(data: counts.$1 + counts.$2);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<List<TransactionEntity>>> getUserTransactions(
    String userId, {
    String orderBy = 'createdAt',
    String sortBy = 'DESC',
    int limit = 10,
    int? offset,
    String? contains,
  }) async {
    try {
      final local = await transactionLocalDatasource.getUserTransactions(
        userId,
        orderBy: orderBy,
        sortBy: sortBy,
        limit: limit,
        offset: offset,
        contains: contains,
      );
      if (local.isFailure) return Result.failure(error: local.error!);

      if (pingService.isConnected) {
        final remote = await transactionRemoteDatasource.getUserTransactions(
          userId,
          orderBy: orderBy,
          sortBy: sortBy,
          limit: limit,
          offset: offset,
          contains: contains,
        );
        if (remote.isFailure) return Result.failure(error: remote.error!);

        final counts = await syncTransactions(local.data!, remote.data!);
        final source = counts.$1 > counts.$2 ? remote.data! : local.data!;
        return Result.success(data: source.map((e) => e.toEntity()).toList());
      }

      return Result.success(data: local.data!.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<TransactionEntity?>> getTransaction(int transactionId) async {
    try {
      final local = await transactionLocalDatasource.getTransaction(transactionId);
      if (local.isFailure) return Result.failure(error: local.error!);

      if (pingService.isConnected) {
        final remote = await transactionRemoteDatasource.getTransaction(transactionId);
        if (remote.isFailure) return Result.failure(error: remote.error!);

        final localList = [if (local.data != null) local.data!];
        final remoteList = [if (remote.data != null) remote.data!];

        final counts = await syncTransactions(localList, remoteList);
        final selected = counts.$1 > counts.$2 ? remote.data : local.data;
        return Result.success(data: selected?.toEntity());
      }

      return Result.success(data: local.data?.toEntity());
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<int>> createTransaction(TransactionEntity transaction) async {
    try {
      final data = TransactionModel.fromEntity(transaction);

      final local = await transactionLocalDatasource.createTransaction(data);
      if (local.isFailure) return Result.failure(error: local.error!);

      if (pingService.isConnected) {
        final remote = await transactionRemoteDatasource.createTransaction(data);
        if (remote.isFailure) return Result.failure(error: remote.error!);
      } else {
        final queueRes = await queuedActionLocalDatasource.createQueuedAction(
          QueuedActionModel(
            id: DateTime.now().millisecondsSinceEpoch,
            repository: 'TransactionRepositoryImpl',
            method: 'createTransaction',
            param: jsonEncode(data.toJson()),
            isCritical: true,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        if (queueRes.isFailure) return Result.failure(error: queueRes.error!);
      }

      return Result.success(data: local.data!);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<void>> deleteTransaction(int transactionId) async {
    try {
      final local = await transactionLocalDatasource.deleteTransaction(transactionId);
      if (local.isFailure) return Result.failure(error: local.error!);

      if (pingService.isConnected) {
        final remote = await transactionRemoteDatasource.deleteTransaction(transactionId);
        if (remote.isFailure) return Result.failure(error: remote.error!);
      } else {
        final queueRes = await queuedActionLocalDatasource.createQueuedAction(
          QueuedActionModel(
            id: DateTime.now().millisecondsSinceEpoch,
            repository: 'TransactionRepositoryImpl',
            method: 'deleteTransaction',
            param: transactionId.toString(),
            isCritical: true,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        if (queueRes.isFailure) return Result.failure(error: queueRes.error!);
      }

      return Result.success(data: null);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  @override
  Future<Result<void>> updateTransaction(TransactionEntity transaction) async {
    try {
      final data = TransactionModel.fromEntity(transaction);

      final local = await transactionLocalDatasource.updateTransaction(data);
      if (local.isFailure) return Result.failure(error: local.error!);

      if (pingService.isConnected) {
        final remote = await transactionRemoteDatasource.updateTransaction(data);
        if (remote.isFailure) return Result.failure(error: remote.error!);
      } else {
        final queueRes = await queuedActionLocalDatasource.createQueuedAction(
          QueuedActionModel(
            id: DateTime.now().millisecondsSinceEpoch,
            repository: 'TransactionRepositoryImpl',
            method: 'updateTransaction',
            param: jsonEncode(data.toJson()),
            isCritical: true,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        if (queueRes.isFailure) return Result.failure(error: queueRes.error!);
      }

      return Result.success(data: null);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  Future<(int, int)> syncTransactions(List<TransactionModel> local, List<TransactionModel> remote) async {
    var syncedToLocalCount = 0;
    var syncedToRemoteCount = 0;
    final processedIds = <int>{};

    for (final localData in local) {
      final remoteMatch = remote.where((r) => r.id == localData.id).firstOrNull;
      processedIds.add(localData.id);

      if (remoteMatch == null) {
        final res = await transactionRemoteDatasource.createTransaction(localData);
        if (res.isSuccess) syncedToRemoteCount += 1;
        continue;
      }

      final updatedAtLocal = DateTime.tryParse(localData.updatedAt ?? '');
      final updatedAtRemote = DateTime.tryParse(remoteMatch.updatedAt ?? '');
      if (updatedAtLocal == null || updatedAtRemote == null) continue;

      final differenceInMinutes = updatedAtRemote.difference(updatedAtLocal).inMinutes;
      final isDiffSignificant = differenceInMinutes.abs() > Constants.minSyncIntervalToleranceForCriticalInMinutes;
      if (!isDiffSignificant) continue;

      if (differenceInMinutes > 0) {
        final res = await transactionLocalDatasource.updateTransaction(remoteMatch);
        if (res.isSuccess) syncedToLocalCount += 1;
      } else if (differenceInMinutes < 0) {
        final res = await transactionRemoteDatasource.updateTransaction(localData);
        if (res.isSuccess) syncedToRemoteCount += 1;
      }
    }

    for (final remoteData in remote) {
      if (processedIds.contains(remoteData.id)) continue;

      final res = await transactionLocalDatasource.createTransaction(remoteData);
      if (res.isSuccess) syncedToLocalCount += 1;
    }

    return (syncedToLocalCount, syncedToRemoteCount);
  }
}
