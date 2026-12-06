import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';
import 'package:flutter_pos/features/auth/domain/export.dart';

@injectable
class SignInWithGoogleUsecase extends OpenUseCase<Result> {
  final AuthRepository _authRepository;

  SignInWithGoogleUsecase(this._authRepository);

  @override
  Future<Result<UserEntity>> execute() => _authRepository.signInWithGoogle();
}
