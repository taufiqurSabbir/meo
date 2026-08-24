import 'dart:async';
import 'package:general/src/features/auth/data/model/user_model.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/core/index.dart';

part 'admin_room_events.dart';
part 'admin_room_states.dart';

class AdminRoomBloc extends Bloc<AdminRoomEvents, AdminRoomStates> {
  final RemoveAdminUC _removeAdminUC;
  final AddAdminUC _addAdminUC;
  final RoomAdminsUC _roomAdminsUC;

  AdminRoomBloc(this._removeAdminUC, this._roomAdminsUC, this._addAdminUC)
      : super(const AdminRoomStates()) {
    on<AddAdminEvent>(_addAdmin);
    on<RemoveAdminEvent>(_removeAdmin);
    on<GetAdminsEvent>(_getAdmins);
    on<RemoveAdminsLocallyEvent>(_removeAdminsLocally);
  }

  Future<void> _addAdmin(
    AddAdminEvent event,
    Emitter<AdminRoomStates> emit,
  ) async {
    emit(state.copyWith(addAdminReqState: RequestState.loading));
    final result = await _addAdminUC.call(
      AddAdminParameter(roomId: event.roomId, userId: event.userId),
    );

    result.fold(
      (left) {
        emit(
          state.copyWith(
            addAdminReqState: handleErrorResponse(left),
            addAdminMsg: NetworkExceptions.getErrorMessage(left),
          ),
        );
        Methods.showToast(
          event.context,
          isError: true,
          message: state.addAdminMsg,
        );
      },
      (right) {
        emit(state.copyWith(
          addAdminReqState: handleLoadedResponse<String>(right),
          addAdminMsg: right,
        ));
        RoomData.instance.adminsInRoom.addAll(
          {event.userId.toString(): event.userId.toString()},
        );

        Methods.showToast(
          navKey.currentState!.context,
          message: right,
        );
        ZegoUIKit.instance.sendInRoomMessage(
          ZegoInRoomMessage.jsonBody(
            message: "${event.name} BeAdMiN",
            attributes: {
              "img": MyDataModel.getInstance().profile?.image ?? "",
                  "bu": MyDataModel.getInstance().bubble ?? "",
                  "buId": MyDataModel.getInstance().bubbleId.toString(),
                  "sL": MyDataModel.getInstance().level?.senderImage ?? "",
                  "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
                  "v": MyDataModel.getInstance().vip1?.img1 ?? "",
                  "c": MyDataModel.getInstance().vip1?.colorName ?? "",
              'type':'message'
            },
          ),
        );

        add(GetAdminsEvent(
            ownerId: event.ownerId.toString(), roomId: event.roomId));
      },
    );
  }

  Future<void> _removeAdmin(
    RemoveAdminEvent event,
    Emitter<AdminRoomStates> emit,
  ) async {
    emit(state.copyWith(removeAdminReqState: RequestState.loading));
    final result = await _removeAdminUC.call(
        RemoveAdminParameter(roomId: event.roomId, userId: event.userId));

    result.fold(
      (left) => emit(
        state.copyWith(
          removeAdminReqState: handleErrorResponse(left),
          removeAdminMsg: NetworkExceptions.getErrorMessage(left),
        ),
      ),
      (right) {
        emit(
          state.copyWith(
            removeAdminMsg: right,
            removeAdminReqState: handleLoadedResponse<String>(right),
          ),
        );
        ZegoUIKit.instance.sendInRoomMessage(
          ZegoInRoomMessage.jsonBody(
            message: "${event.name} removedFromAdmins",
            attributes: {
              "img": MyDataModel.getInstance().profile?.image ?? "",
                  "bu": MyDataModel.getInstance().bubble ?? "",
                  "buId": MyDataModel.getInstance().bubbleId.toString(),
                  "sL": MyDataModel.getInstance().level?.senderImage ?? "",
                  "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
                  "v": MyDataModel.getInstance().vip1?.img1 ?? "",
                  "c": MyDataModel.getInstance().vip1?.colorName ?? "",
              'type':'message'

            },
          ),
        );
        RoomData.instance.adminsInRoom.remove(event.userId.toString());
        di<AdminRoomBloc>().add(RemoveAdminsLocallyEvent(userId: event.userId));
        add(GetAdminsEvent(
            ownerId: event.ownerId.toString(), roomId: event.roomId));
      },
    );
  }

  Future<void> _getAdmins(
    GetAdminsEvent event,
    Emitter<AdminRoomStates> emit,
  ) async {
    if (event.isLoading == true) {
      emit(state.copyWith(adminsReqState: RequestState.loading));
    }
    final result = await _roomAdminsUC.call(
      GetAdminParameter(
        ownerId: event.ownerId,
        roomId: event.roomId,
      ),
    );

    result.fold(
      (left) => emit(state.copyWith(
          adminsReqState: handleErrorResponse(left),
          fetchAdminsMessage: NetworkExceptions.getErrorMessage(left))),
      (right) => emit(state.copyWith(
          admins: right,
          adminsReqState: handleLoadedResponse<List<UserModel>>(right),
          fetchAdminsMessage: StringManager.success.tr())),
    );
  }

  Future<void> _removeAdminsLocally(
    RemoveAdminsLocallyEvent event,
    Emitter<AdminRoomStates> emit,
  ) async {
    List<UserModel> admins = List.from(state.admins);
    admins.removeWhere((element) => element.id.toString() == event.userId);
    emit(state.copyWith(admins: admins));
  }
}
