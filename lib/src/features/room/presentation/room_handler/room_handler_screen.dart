import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class RoomHandlerScreen extends StatefulWidget {
  final String roomId;
  const RoomHandlerScreen({super.key, required this.roomId});

  @override
  State<RoomHandlerScreen> createState() => _RoomHandlerScreenState();
}

class _RoomHandlerScreenState extends State<RoomHandlerScreen> {
  @override
  void initState() {
    di<RoomHandlerBloc>().add(
      EnterRoomEvent(
        context,
        isVip: 0,
        roomId: widget.roomId,
        roomPassword: "",
      ),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RoomHandlerBloc, RoomHandlerStates>(
      bloc: di<RoomHandlerBloc>(),
      listener: (context, state) {
        if (state is EnterRoomSuccesMessageState) {
          Navigator.pop(context);
          RoomData.instance.room = state.room;

          Navigator.pushNamed(
            navKey.currentState!.context,
            state.room.streamType == "live"
                ? Routes.singleVideoHomeScreen
                : Routes.roomScreen,
            arguments: RoomParameter(
              roomId: state.room.id.toString(),
              ownerId: state.room.ownerId.toString(),
              myDataModel: MyDataModel.getInstance(),
              isLocked: true,
              fromDynamicLink: true,
              isHost: MyDataModel.getInstance().id == state.room.ownerId,
              isGame: false,
              specialIdImage: MyDataModel.getInstance().id == state.room.ownerId
                  ? MyDataModel.getInstance().specialIdImage
                  : state.room.ownerSpecialId,
              imageColorEntity:
                  MyDataModel.getInstance().id == state.room.ownerId
                      ? MyDataModel.getInstance().imageColorEntity
                      : state.room.ownerImageColor,
            ),
          );
        } else if (state is EnterRoomErrorMessageState) {
          Navigator.pop(context);
          Methods.showToast(
            context,
            message: state.errorMessage,
            isError: true,
          );
        }
      },
      child: Scaffold(
        backgroundColor: ColorManager.white,
        body: Center(
          child: SizedBox(
            height: 320.h,
            child: LoadingAnimationWidget.staggeredDotsWave(
              color: ColorManager.primary,
              size: 35.h,
            ),
          ),
        ),
      ),
    );
  }
}
