part of 'auth_platform_bloc.dart';

class AuthPlatformState extends Equatable {
  final GoogleEntity? userDataWithGoogle;
  final RequestState requestStateGoogle;
  final String msgErrorGoogle;

  final AuthWithHuaweiModel? userDataWithHuawei;
  final RequestState requestStateHuawei;
  final String msgErrorHuawei;

  final AppleEntity? userDataWithApple;
  final RequestState requestStateApple;
  final String msgErrorApple;

  const AuthPlatformState({
    this.userDataWithGoogle,
    this.msgErrorGoogle = '',
    this.requestStateGoogle = RequestState.idle,
    this.userDataWithHuawei,
    this.msgErrorHuawei = '',
    this.requestStateHuawei = RequestState.idle,
    this.userDataWithApple,
    this.msgErrorApple = '',
    this.requestStateApple = RequestState.idle,
  });

  AuthPlatformState copyWith({
    GoogleEntity? userDataWithGoogle,
    RequestState? requestStateGoogle,
    String? msgErrorGoogle,
    AuthWithHuaweiModel? userDataWithHuawei,
    RequestState? requestStateHuawei,
    String? msgErrorHuawei,
    AppleEntity? userDataWithApple,
    RequestState? requestStateApple,
    String? msgErrorApple,
  }) =>
      AuthPlatformState(
        userDataWithGoogle: userDataWithGoogle ?? this.userDataWithGoogle,
        requestStateGoogle: requestStateGoogle ?? this.requestStateGoogle,
        msgErrorGoogle: msgErrorGoogle ?? this.msgErrorGoogle,
        userDataWithHuawei: userDataWithHuawei ?? this.userDataWithHuawei,
        requestStateHuawei: requestStateHuawei ?? this.requestStateHuawei,
        msgErrorHuawei: msgErrorHuawei ?? this.msgErrorHuawei,
        userDataWithApple: userDataWithApple ?? this.userDataWithApple,
        requestStateApple: requestStateApple ?? this.requestStateApple,
        msgErrorApple: msgErrorApple ?? this.msgErrorApple,
      );

  @override
  List<Object?> get props => [
        userDataWithGoogle,
        msgErrorGoogle,
        requestStateGoogle,
        userDataWithHuawei,
        msgErrorHuawei,
        requestStateHuawei,
        userDataWithApple,
        msgErrorApple,
        requestStateApple,
      ];
}
