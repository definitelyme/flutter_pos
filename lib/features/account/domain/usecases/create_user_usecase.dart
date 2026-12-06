import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';

@injectable
class CreateUserUsecase extends UseCase<Result, UserEntity> {
  final UserRepository _userRepository;

  CreateUserUsecase(this._userRepository);

  @override
  Future<Result<String>> execute(UserEntity user) async {
    final existing = await _userRepository.getUser(user.id);
    if (existing.data != null) {
      return Result.success(data: existing.data!.id);
    }

    return _userRepository.createUser(user);
  }
}
