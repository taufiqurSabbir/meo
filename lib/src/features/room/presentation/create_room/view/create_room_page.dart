import 'dart:io';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/room/room.dart';

part 'components/form_add_info_body.dart';
part 'components/pick_image_body.dart';

class CreateRoomPage extends StatelessWidget {
  const CreateRoomPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.offWhite,
      resizeToAvoidBottomInset: false,
      appBar: AppBarWidget(
        backgroundColor: ColorManager.offWhite,
        title: StringManager.createRoom.tr(),
      ),
      body: BlocBuilder<CreateRoomBloc, CreateRoomStates>(
        bloc: di<CreateRoomBloc>(),
        builder: (context, state) {
          return BlocListener<FetchUserDataBloc, FetchUserDataState>(
            bloc: di<FetchUserDataBloc>(),
            listener: (_, userState) {

              if ( state.reqState.isLoaded) {
                RoomData.instance.room = EnterRoomModel(
                  ownerId: MyDataModel.getInstance().id,
                  id: MyDataModel.getInstance().myRoomData?.id ?? 0,
                  roomName: MyDataModel.getInstance().myRoomData?.name ?? "",
                  roomCover: MyDataModel.getInstance().myRoomData?.cover ?? "",
                  roomBackground:
                      MyDataModel.getInstance().myRoomData?.background ?? "",
                  mode: MyDataModel.getInstance().myRoomData?.mode.toString() ??
                      '',
                  uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
                  giftPrice:
                      MyDataModel.getInstance().myRoomData?.giftPrice ?? "",
                );

                Navigator.pop(context);
                Navigator.pushNamed(
                  navKey.currentState!.context,
                  Routes.roomScreen,
                  arguments: RoomParameter(
                    myDataModel: MyDataModel.getInstance(),
                    roomId: '${MyDataModel.getInstance().myRoomData?.id}',
                    ownerId: '${MyDataModel.getInstance().id}',
                    isHost: true,
                    isLocked: false,
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              child: Column(
                children: [
                  25.hBox,
                  const PickImageBody(),
                  10.wBox,
                  15.hBox,
                  const _FormAddInfoBody(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
