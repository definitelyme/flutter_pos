import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pos/core/presentation/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart' hide AuthProvider;
import 'package:flutter_pos/features/dashboard/presentation/export.dart';
import 'package:flutter_pos/features/home/presentation/export.dart';
import 'package:flutter_pos/features/products/presentation/export.dart';

void main() {
  const email = 'khambalia.meitnerium.calcium@mercor.expert';

  testWidgets('a long email fits beside the sync button on a phone screen', (tester) async {
    // Samsung SM-A166B: 1080 x 2340 pixels at 450 dpi.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardNotifierProvider.overrideWith(
            () => _FakeDashboardNotifier(
              const DashboardState(
                isLoaded: true,
                isHasQueuedActions: true,
                user: UserEntity(id: 'test-cashier', name: 'John Doe', email: email),
              ),
            ),
          ),
          productsNotifierProvider.overrideWith(_FakeProductsNotifier.new),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull, reason: 'the header must not overflow');
    expect(find.text(email), findsNothing, reason: 'the whole email does not fit, so it is shortened');

    // The test font draws every character almost a full em wide, so only a little of the
    // part before @ fits here. On a phone, with the app's real font, more of it shows.
    final shownEmail = find.byWidgetPredicate((widget) => widget is Text && (widget.data?.contains('***') ?? false));
    expect(shownEmail, findsOneWidget);
    final shown = tester.widget<Text>(shownEmail).data!;
    expect(shown, startsWith('k'));
    expect(shown, endsWith('@mercor.expert'));

    final syncButton = find.ancestor(of: find.text('Synced'), matching: find.byType(AppButton));
    expect(tester.getRect(shownEmail).right, lessThanOrEqualTo(tester.getRect(syncButton).left));
  });
}

class _FakeDashboardNotifier extends DashboardNotifier {
  _FakeDashboardNotifier(this._initial);

  final DashboardState _initial;

  @override
  DashboardState build() => _initial;

  @override
  Future<void> checkIsHasQueuedActions() async {}
}

class _FakeProductsNotifier extends ProductsNotifier {
  @override
  ProductsState build() => const ProductsState(allProducts: []);

  @override
  Future<void> getAllProducts({int? offset, String? contains}) async {}
}
