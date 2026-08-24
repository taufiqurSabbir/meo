part of 'get_my_data_bloc.dart';

class FetchUserDataState extends Equatable {
  final MyDataEntity? userEntity;
  final Map<String, dynamic>? bannerData;
  final RequestState reqState, reqStateUser;
  final String message;
  final UserEntity? otherUserEntity;
  final int? statusError;
  final bool showTitle;
  final int currentIndex;
  final int lengthIndicator;

  const FetchUserDataState({
    this.userEntity,
    this.bannerData,
    this.message = '',
    this.reqState = RequestState.loading,
    this.reqStateUser = RequestState.loading,
    this.otherUserEntity,
    this.statusError,
    this.showTitle = false,
    this.currentIndex = 0,
    this.lengthIndicator = 0,
  });

  FetchUserDataState copyWith({
    MyDataEntity? userEntity,
    Map<String, dynamic>? bannerData,
    RequestState? reqState,
    RequestState? reqStateUser,
    String? message,
    UserEntity? otherUserEntity,
    int? statusError,
    bool? showTitle,
    int? currentIndex,
    int? lengthIndicator,
  }) {
    return FetchUserDataState(
      userEntity: userEntity ?? this.userEntity,
      bannerData: bannerData ?? this.bannerData,
      reqState: reqState ?? this.reqState,
      reqStateUser: reqStateUser ?? this.reqStateUser,
      message: message ?? this.message,
      otherUserEntity: otherUserEntity ?? this.otherUserEntity,
      statusError: statusError ?? this.statusError,
      showTitle: showTitle ?? this.showTitle,
      currentIndex: currentIndex ?? this.currentIndex,
      lengthIndicator: lengthIndicator ?? this.lengthIndicator,
    );
  }

  @override
  List<Object?> get props => [
        userEntity,
        bannerData,
        reqState,
        reqStateUser,
        otherUserEntity,
        message,
        statusError,
        showTitle,
        currentIndex,
        lengthIndicator,
      ];
}
