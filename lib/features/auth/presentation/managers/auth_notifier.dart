import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';
import 'package:flutter_pos/features/auth/domain/export.dart';
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';
import 'package:flutter_pos/utils/utils.dart';

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  GetCurrentUserUsecase get _getCurrentUser => getIt();
  SignInWithGoogleUsecase get _signInWithGoogle => getIt();
  SignInWithTestAccountUsecase get _signInWithTestAccount => getIt();
  CreateUserUsecase get _createUser => getIt();
  SignOutUsecase get _signOut => getIt();

  @override
  AuthState build() {
    unawaited(_initialize());
    return const AuthState(isChecking: true);
  }

  Future<void> _initialize() async {
    try {
      final res = await _getCurrentUser.execute();
      final user = res.data;
      cl('isAuthenticated: ${user != null}');
      state = AuthState(user: user);
    } catch (_) {
      state = const AuthState();
    }
  }

  Future<Result<String>> signIn() async => _completeSignIn(_signInWithGoogle.execute);

  Future<Result<String>> signInWithTestAccount() async => _completeSignIn(_signInWithTestAccount.execute);

  Future<Result<String>> _completeSignIn(Future<Result<UserEntity>> Function() authenticate) async {
    final res = await authenticate();
    if (res.isFailure) return Result.failure(error: res.error!);

    final user = res.data!;
    final createRes = await _createUser.execute(user);
    if (createRes.isFailure) return Result.failure(error: createRes.error!);

    state = AuthState(user: user);
    return createRes;
  }

  Future<Result<void>> signOut() async {
    final res = await _signOut.execute();
    if (res.isFailure) return Result.failure(error: res.error!);

    state = const AuthState();
    return Result.success(data: null);
  }
}
