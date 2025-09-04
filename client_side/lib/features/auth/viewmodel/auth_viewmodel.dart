import 'package:client_side/core/providers/current_user_notifier.dart';
import 'package:client_side/core/models/user_model.dart';
import 'package:client_side/features/auth/repositories/auth_local_repository.dart';
import 'package:client_side/features/auth/repositories/auth_remote_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'auth_viewmodel.g.dart';

@riverpod
class AuthViewmodel extends _$AuthViewmodel {
  late AuthRemoteRepository _authRemoteRepository;
  late AuthLocalRepository _authLocalRepository;
  late CurrentUserNotifier _currentUserNotifier;
  @override
  AsyncValue<UserModel>? build() {
    _authRemoteRepository = ref.watch(authRemoteRepositoryProvider);
    _authLocalRepository = ref.watch(authLocalRepositoryProvider);
    _currentUserNotifier = ref.watch(currentUserNotifierProvider.notifier);
    return null;
  }

  Future<void> initSharedPreferences() async {
    await _authLocalRepository.init();
  }

  Future<void> signUpUser({
    required String name,
    required String email,
    required String password,
  }) async {
    state = AsyncValue.loading();
    final res = await _authRemoteRepository.signup(
      name: name,
      password: password,
      email: email,
    );
    final val = switch (res) {
      Left(value: final l) => state = AsyncValue.error(
        l.message,
        StackTrace.current,
      ),
      Right(value: final r) => state = AsyncValue.data(r),
    };
    print(val);
  }

  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    state = AsyncValue.loading();
    final res = await _authRemoteRepository.logIn(
      password: password,
      email: email,
    );
    final val = switch (res) {
      Left(value: final l) => state = AsyncValue.error(
        l.message,
        StackTrace.current,
      ),
      Right(value: final r) => _loginSuccess(user: r),
    };
    print(val);
  }

  AsyncValue<UserModel>? _loginSuccess({required UserModel user}) {
    _authLocalRepository.setToken(token: user.token);
    _currentUserNotifier.addUser(user: user);
    return state = AsyncValue.data(user);
  }

  Future<UserModel?> getData() async {
    state = AsyncValue.loading();
    final token = _authLocalRepository.getToken();
    if (token != null) {
      final response = await _authRemoteRepository.getCurrentUserData(
        token: token,
      );
      final val = switch (response) {
        Left(value: final l) => state = AsyncValue.error(
          l.message,
          StackTrace.current,
        ),
        Right(value: final r) => _getDataSuccess(user: r),
      };

      return val.value;
    }
    return null;
  }

  AsyncValue<UserModel> _getDataSuccess({required UserModel user}) {
    _currentUserNotifier.addUser(user: user);
    return state = AsyncValue.data(user);
  }
}
