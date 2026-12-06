import 'package:injectable/injectable.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';

@injectable
class DeleteUserUsecase extends UseCase<Result, String> {
  final UserRepository _userRepository;

  DeleteUserUsecase(this._userRepository);

  @override
  Future<Result<void>> execute(String userId) => _userRepository.deleteUser(userId);
}
