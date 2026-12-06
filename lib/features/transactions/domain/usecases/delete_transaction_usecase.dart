import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';

@injectable
class DeleteTransactionUsecase extends UseCase<Result, int> {
  final TransactionRepository _transactionRepository;

  DeleteTransactionUsecase(this._transactionRepository);

  @override
  Future<Result<void>> execute(int transactionId) => _transactionRepository.deleteTransaction(transactionId);
}
