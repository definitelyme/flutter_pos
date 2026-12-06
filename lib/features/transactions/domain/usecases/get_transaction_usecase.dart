import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';

@injectable
class GetTransactionUsecase extends UseCase<Result, int> {
  final TransactionRepository _transactionRepository;

  GetTransactionUsecase(this._transactionRepository);

  @override
  Future<Result<TransactionEntity?>> execute(int transactionId) =>
      _transactionRepository.getTransaction(transactionId);
}
