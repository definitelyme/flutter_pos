import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';

@injectable
class SyncAllUserTransactionsUsecase extends UseCase<Result, String> {
  final TransactionRepository _transactionRepository;

  SyncAllUserTransactionsUsecase(this._transactionRepository);

  @override
  Future<Result<int>> execute(String userId) => _transactionRepository.syncAllUserTransactions(userId);
}
