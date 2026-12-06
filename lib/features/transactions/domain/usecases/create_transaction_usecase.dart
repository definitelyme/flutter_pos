import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';

@injectable
class CreateTransactionUsecase extends UseCase<Result, TransactionEntity> {
  final TransactionRepository _transactionRepository;

  CreateTransactionUsecase(this._transactionRepository);

  @override
  Future<Result<int>> execute(TransactionEntity transaction) =>
      _transactionRepository.createTransaction(transaction);
}
