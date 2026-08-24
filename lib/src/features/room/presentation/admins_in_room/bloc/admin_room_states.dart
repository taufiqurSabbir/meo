part of 'admin_room_bloc.dart';

class AdminRoomStates extends Equatable {
  final List<UserEntity> admins;
  final RequestState adminsReqState;
  final String fetchAdminsMessage;
  final String addAdminMsg;
  final String removeAdminMsg;
  final RequestState addAdminReqState;
  final RequestState removeAdminReqState;

  const AdminRoomStates({
    this.admins = const [],
    this.fetchAdminsMessage = '',
    this.addAdminMsg = '',
    this.adminsReqState = RequestState.idle,
    this.removeAdminMsg = '',
    this.addAdminReqState = RequestState.idle,
    this.removeAdminReqState = RequestState.idle,
  });

  AdminRoomStates copyWith({
    List<UserEntity>? admins,
    String? fetchAdminsMessage,
    String? addAdminMsg,
    RequestState? adminsReqState,
    String? removeAdminMsg,
    String? errorPickImage,
    RequestState? addAdminReqState,
    RequestState? removeAdminReqState,
  }) {
    return AdminRoomStates(
      admins: admins ?? this.admins,
      fetchAdminsMessage: fetchAdminsMessage ?? this.fetchAdminsMessage,
      addAdminMsg: addAdminMsg ?? this.addAdminMsg,
      adminsReqState: adminsReqState ?? this.adminsReqState,
      removeAdminMsg: removeAdminMsg ?? this.removeAdminMsg,
      removeAdminReqState:
          removeAdminReqState ?? this.removeAdminReqState,
      addAdminReqState:
          addAdminReqState ?? this.addAdminReqState,
    );
  }

  @override
  List<Object?> get props => [
        admins,
        fetchAdminsMessage,
        addAdminMsg,
        adminsReqState,
        removeAdminMsg,
        removeAdminReqState,
        addAdminReqState
      ];
}
