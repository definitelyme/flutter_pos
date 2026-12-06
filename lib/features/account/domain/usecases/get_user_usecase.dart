import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';

@injectable
class GetUserUsecase extends UseCase<Result, String> {
  final UserRepository _userRepository;

  GetUserUsecase(this._userRepository);

  @override
  Future<Result<UserEntity?>> execute(String userId) => _userRepository.getUser(userId);
}
