import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';

@injectable
class UpdateUserUsecase extends UseCase<Result, UserEntity> {
  final UserRepository _userRepository;

  UpdateUserUsecase(this._userRepository);

  @override
  Future<Result<void>> execute(UserEntity user) => _userRepository.updateUser(user);
}
