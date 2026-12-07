import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pos/features/transactions/domain/export.dart';
import 'package:flutter_pos/features/transactions/presentation/export.dart';

void main() {
  const oneSale = TransactionEntity(
    id: 1796642877698,
    paymentMethod: 'cash',
    receivedAmount: 170000,
    returnAmount: 0,
    totalAmount: 170000,
    totalOrderedProduct: 1,
    createdAt: '2026-12-07T12:27:00.000',
    updatedAt: '2026-12-07T12:27:00.000',
  );

  Future<_CountingTransactionsNotifier> pumpScreen(WidgetTester tester, List<TransactionEntity> transactions) async {
    final notifier = _CountingTransactionsNotifier(TransactionsState(allTransactions: transactions));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [transactionsNotifierProvider.overrideWith(() => notifier)],
        child: const MaterialApp(home: TransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return notifier;
  }

  Future<void> pullDown(WidgetTester tester) async {
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('pull to refresh reloads a list that fits on the screen', (tester) async {
    final notifier = await pumpScreen(tester, [oneSale]);
    expect(notifier.loads, 1, reason: 'the screen loads once when it opens');

    await pullDown(tester);

    expect(notifier.loads, 2);
  });

  testWidgets('pull to refresh reloads an empty list', (tester) async {
    final notifier = await pumpScreen(tester, []);
    expect(notifier.loads, 1, reason: 'the screen loads once when it opens');

    await pullDown(tester);

    expect(notifier.loads, 2);
  });
}

class _CountingTransactionsNotifier extends TransactionsNotifier {
  _CountingTransactionsNotifier(this._initial);

  final TransactionsState _initial;
  int loads = 0;

  @override
  TransactionsState build() => _initial;

  @override
  Future<void> getAllTransactions({int? offset, String? contains}) async {
    loads++;
  }
}
