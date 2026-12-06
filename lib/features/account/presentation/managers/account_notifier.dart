import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/domain/export.dart';
import 'package:flutter_pos/core/storage/domain/export.dart';
import 'package:flutter_pos/features/account/domain/export.dart';
import 'package:flutter_pos/features/account/presentation/export.dart';
import 'package:flutter_pos/features/auth/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';

final accountNotifierProvider = NotifierProvider.autoDispose<AccountNotifier, AccountFormState>(
  AccountNotifier.new,
);

class AccountNotifier extends AutoDisposeNotifier<AccountFormState> {
  GetUserUsecase get _getUser => getIt();
  UploadUserPhotoUsecase get _uploadUserPhoto => getIt();
  UpdateUserUsecase get _updateUser => getIt();

  @override
  AccountFormState build() => const AccountFormState();

  String _requireUserId() {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) return authState.user!.id;
    throw 'Unauthenticated!';
  }

  Future<void> initProfileForm() async {
    final res = await _getUser.execute(_requireUserId());
    if (res.isFailure) throw res.error ?? 'Failed to load data';

    state = state.copyWith(
      imageUrl: res.data?.imageUrl,
      name: res.data?.name,
      email: res.data?.email,
      phone: res.data?.phone,
      isLoaded: true,
    );
  }

  Future<Result<void>> updatedUser() async {
    try {
      final userId = _requireUserId();
      var imageUrl = state.imageUrl;

      if (state.imageFile != null) {
        final uploadRes = await _uploadUserPhoto.execute(state.imageFile!.path);
        imageUrl = uploadRes.data;
      }

      final user = UserEntity(
        id: userId,
        email: state.email,
        phone: state.phone,
        name: state.name!,
        imageUrl: imageUrl ?? '',
      );

      return _updateUser.execute(user);
    } catch (e) {
      return Result.failure(error: e);
    }
  }

  void onChangedImage(File value) => state = state.copyWith(imageFile: value);
  void onChangedName(String value) => state = state.copyWith(name: value);
  void onChangedEmail(String value) => state = state.copyWith(email: value);
  void onChangedPhone(String value) => state = state.copyWith(phone: value);
}
