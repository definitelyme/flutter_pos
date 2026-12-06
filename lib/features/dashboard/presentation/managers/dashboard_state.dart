import 'package:flutter_pos/features/account/domain/export.dart';

class DashboardState {
  final bool isLoaded;
  final bool isHasInternet;
  final bool isHasQueuedActions;
  final bool isSyncronizing;
  final UserEntity? user;

  const DashboardState({
    this.isLoaded = false,
    this.isHasInternet = true,
    this.isHasQueuedActions = false,
    this.isSyncronizing = false,
    this.user,
  });

  DashboardState copyWith({
    bool? isLoaded,
    bool? isHasInternet,
    bool? isHasQueuedActions,
    bool? isSyncronizing,
    UserEntity? user,
  }) {
    return DashboardState(
      isLoaded: isLoaded ?? this.isLoaded,
      isHasInternet: isHasInternet ?? this.isHasInternet,
      isHasQueuedActions: isHasQueuedActions ?? this.isHasQueuedActions,
      isSyncronizing: isSyncronizing ?? this.isSyncronizing,
      user: user ?? this.user,
    );
  }
}
