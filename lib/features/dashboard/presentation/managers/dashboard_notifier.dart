import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/data/export.dart';
import 'package:flutter_pos/core/presentation/export.dart';
import 'package:flutter_pos/core/sync/queued_action/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart' hide AuthProvider;
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/features/dashboard/presentation/export.dart';
import 'package:flutter_pos/features/products/domain/export.dart';
import 'package:flutter_pos/features/products/presentation/export.dart';
import 'package:flutter_pos/features/transactions/domain/export.dart';
import 'package:flutter_pos/managers/export.dart';

final dashboardNotifierProvider = NotifierProvider<DashboardNotifier, DashboardState>(
  DashboardNotifier.new,
);

class DashboardNotifier extends Notifier<DashboardState> {
  DeviceInfoService get _deviceInfoService => getIt();
  PingService get _pingService => getIt();
  GetUserUsecase get _getUser => getIt();
  SyncAllUserProductsUsecase get _syncAllUserProducts => getIt();
  SyncAllUserTransactionsUsecase get _syncAllUserTransactions => getIt();
  ExecuteAllQueuedActionUsecase get _executeAllQueuedAction => getIt();
  GetAllQueuedActionUsecase get _getAllQueuedAction => getIt();

  @override
  DashboardState build() => const DashboardState();

  String _requireUserId() {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) return authState.user!.id;
    throw 'Unauthenticated!';
  }

  Future<void> initDashboardProvider() async {
    await startPingService();
    await getAndSyncAllUserData();
  }

  Future<void> startPingService() async {
    final isPhysicalDevice = await _deviceInfoService.checkDeviceType();

    unawaited(_pingService.startPing(host: isPhysicalDevice ? '8.8.8.8' : '127.0.0.1'));
    _pingService.addConnectionStatusListener(onHasInternet);
  }

  Future<void> checkAndSyncAllData() async {
    if (!state.isLoaded || !_pingService.isConnected) return;

    try {
      state = state.copyWith(isSyncronizing: true);

      final executedCount = await executeAllQueuedActions();
      await getAndSyncAllUserData();

      if (executedCount > 0) {
        unawaited(AppSnackBar.show('$executedCount queues executed'));
      }

      unawaited(checkIsHasQueuedActions());
      state = state.copyWith(isSyncronizing: false);
    } catch (e) {
      state = state.copyWith(isSyncronizing: false);
      unawaited(AppSnackBar.showError('Failed to sync data\n\n${e.toString()}'));
    }
  }

  Future<void> getAndSyncAllUserData() async {
    final userId = _requireUserId();

    final results = await Future.wait([
      _getUser.execute(userId),
      _syncAllUserProducts.execute(userId),
      _syncAllUserTransactions.execute(userId),
    ]);

    if (results.first.isSuccess) {
      state = state.copyWith(user: results.first.data as UserEntity?);
    }

    if (results[1].isFailure) unawaited(AppSnackBar.showError('Failed to sync product data'));
    if (results[2].isFailure) unawaited(AppSnackBar.showError('Failed to sync transaction data'));

    unawaited(ref.read(productsNotifierProvider.notifier).getAllProducts());
    unawaited(checkIsHasQueuedActions());

    state = state.copyWith(isLoaded: true);
  }

  Future<int> executeAllQueuedActions() async {
    final queuedActions = await getQueuedActions();
    if (queuedActions.isEmpty) return 0;

    final res = await _executeAllQueuedAction.execute(queuedActions);
    return res.data?.where((succeeded) => succeeded).length ?? 0;
  }

  Future<List<QueuedActionEntity>> getQueuedActions() async {
    final res = await _getAllQueuedAction.execute();
    return res.data ?? [];
  }

  Future<void> onHasInternet(bool value) async {
    state = state.copyWith(isHasInternet: value);
    if (value) unawaited(checkAndSyncAllData());
  }

  Future<void> checkIsHasQueuedActions() async {
    final isEmpty = (await getQueuedActions()).isEmpty;
    state = state.copyWith(isHasQueuedActions: isEmpty);
  }
}
