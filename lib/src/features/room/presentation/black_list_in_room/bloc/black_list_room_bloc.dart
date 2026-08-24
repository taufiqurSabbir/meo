import 'dart:async';
import 'package:general/src/features/auth/data/model/user_model.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/room/domain/use_case/get_room_black_list_uc.dart';
import 'package:general/src/features/room/domain/use_case/remove_user_from_black_uc.dart';
import 'package:general/src/core/index.dart';

part 'black_list_room_states.dart';
part 'black_list_room_events.dart';

class BlockListRoomBloc extends Bloc<BlockListRoomEvents, BlockListRoomStates> {
  final GetRoomBlockListUC _getRoomBlockListUC;
  final RemoveUserFromBlackUc _removeUserFromBlackUc;

  BlockListRoomBloc(this._getRoomBlockListUC, this._removeUserFromBlackUc)
      : super(const BlockListRoomStates()) {
    on<GetUsersBlockListEvent>(_getRoomBlockList);
    on<RemoveUsersBlockListEvent>(_removeUserFromBlack);
  }

  Future<void> _removeUserFromBlack(RemoveUsersBlockListEvent event,
      Emitter<BlockListRoomStates> emit) async {
    emit(state.copyWith(removeUserReqState: RequestState.loading));
    final result = await _removeUserFromBlackUc.call(
        RemoveAdminParameter(roomId: event.roomId, userId: event.userId));

    result.fold(
      (l) {
        emit(state.copyWith(
            removeUserReqState: handleErrorResponse(l),
            removeUserMsg: NetworkExceptions.getErrorMessage(l)));
      },
      (r) {
        add(GetUsersBlockListEvent(roomId: event.roomId));
        emit(state.copyWith(
            removeUserMsg: r,
            removeUserReqState: handleLoadedResponse<String>(r)));
      },
    );
  }

  Future<void> _getRoomBlockList(
      GetUsersBlockListEvent event, Emitter<BlockListRoomStates> emit) async {
    emit(state.copyWith(reqState: RequestState.loading));
    final result = await _getRoomBlockListUC.call(event.roomId);

    result.fold(
      (l) => emit(state.copyWith(
          reqState: handleErrorResponse(l),
          fetchUsersMessage: NetworkExceptions.getErrorMessage(l))),
      (r) => emit(state.copyWith(
        users: r.data,
        reqState: handleLoadedResponse<List<UserModel>>(r.data),
      )),
    );
  }
}
