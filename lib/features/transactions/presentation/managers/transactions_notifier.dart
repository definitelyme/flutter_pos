import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';
import 'package:flutter_pos/features/transactions/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';

final transactionsNotifierProvider = NotifierProvider<TransactionsNotifier, TransactionsState>(
  TransactionsNotifier.new,
);

class TransactionsNotifier extends Notifier<TransactionsState> {
  GetUserTransactionsUsecase get _getUserTransactions => getIt();

  @override
  TransactionsState build() => const TransactionsState();

  String _requireUserId() {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) return authState.user!.id;
    throw 'Unauthenticated!';
  }

  void resetTransactions() {
    state = const TransactionsState();
  }

  Future<void> getAllTransactions({int? offset, String? contains}) async {
    final userId = _requireUserId();
    if (offset != null) {
      state = state.copyWith(isLoadingMore: true);
    }

    final params = BaseParams(
      param: userId,
      offset: offset,
      contains: contains,
    );

    final res = await _getUserTransactions.execute(params);
    if (res.isFailure) {
      state = state.copyWith(isLoadingMore: false);
      throw res.error ?? 'Failed to load data';
    }

    final incoming = res.data ?? [];
    final updated = offset == null ? incoming : [...?state.allTransactions, ...incoming];
    state = state.copyWith(allTransactions: updated, isLoadingMore: false);
  }
}
