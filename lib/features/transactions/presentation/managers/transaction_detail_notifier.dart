import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/features/transactions/domain/export.dart';
import 'package:flutter_pos/managers/export.dart';

final transactionDetailNotifierProvider = NotifierProvider.autoDispose<TransactionDetailNotifier, TransactionEntity?>(
  TransactionDetailNotifier.new,
);

class TransactionDetailNotifier extends AutoDisposeNotifier<TransactionEntity?> {
  GetTransactionUsecase get _getTransaction => getIt();

  @override
  TransactionEntity? build() => null;

  Future<TransactionEntity?> getTransactionDetail(int id) async {
    final res = await _getTransaction.execute(id);
    if (res.isFailure) throw res.error ?? 'Failed to load data';

    state = res.data;
    return res.data;
  }
}
