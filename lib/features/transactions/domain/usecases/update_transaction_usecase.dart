import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';

@injectable
class UpdateTransactionUsecase extends UseCase<Result, TransactionEntity> {
  final TransactionRepository _transactionRepository;

  UpdateTransactionUsecase(this._transactionRepository);

  @override
  Future<Result<void>> execute(TransactionEntity transaction) =>
      _transactionRepository.updateTransaction(transaction);
}
