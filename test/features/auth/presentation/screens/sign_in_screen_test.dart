import 'package:flutter/material.dart';
import 'package:flutter_pos/features/account/domain/export.dart' hide AuthProvider;
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/features/dashboard/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppRoutes routes;

  Widget createTestWidget({
    AuthState authState = const AuthState(),
    DashboardState? dashboardState,
  }) {
    final effectiveDashboardState =
        dashboardState ??
        const DashboardState(
          isLoaded: false,
          isHasInternet: false,
          isHasQueuedActions: false,
          isSyncronizing: false,
          user: UserEntity(id: ''),
        );

    return ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith(() {
          return _FakeAuthNotifier(authState);
        }),
        dashboardNotifierProvider.overrideWith(() {
          return _FakeDashboardNotifier(effectiveDashboardState);
        }),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          routes = ref.watch(appRoutesProvider);
          return MaterialApp.router(
            routerConfig: routes.router,
          );
        },
      ),
    );
  }

  group('SignInScreen Widget Tests', () {
    testWidgets('should display all UI elements', (tester) async {
      // act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // assert
      expect(find.text('Welcome!'), findsOneWidget);
      expect(find.text('Welcome to Flutter POS app'), findsOneWidget);
      expect(find.text('Sign In With Google'), findsOneWidget);
    });

    testWidgets('should display sign in button', (tester) async {
      // act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // assert
      final button = find.text('Sign In With Google');
      expect(button, findsOneWidget);
    });
  });

  group('SignInScreen Layout Tests', () {
    testWidgets('should have proper layout structure', (tester) async {
      // act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // assert
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Column), findsWidgets);
    });
  });
}

class _FakeAuthNotifier extends AuthNotifier {
  final AuthState _initialState;
  _FakeAuthNotifier(this._initialState);

  @override
  AuthState build() => _initialState;
}

class _FakeDashboardNotifier extends DashboardNotifier {
  final DashboardState _initialState;

  _FakeDashboardNotifier(this._initialState);

  @override
  DashboardState build() => _initialState;
}
