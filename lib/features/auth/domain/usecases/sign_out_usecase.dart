import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/auth/domain/export.dart';

@injectable
class SignOutUsecase extends OpenUseCase<Result> {
  final AuthRepository _authRepository;

  SignOutUsecase(this._authRepository);

  @override
  Future<Result<void>> execute() => _authRepository.signOut();
}
