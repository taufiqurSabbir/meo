import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/manager/room_manager/on_room_bloc.dart';
import 'package:general/src/features/room/presentation/manager/room_manager/on_room_events.dart';

class ChooseModeRoom extends StatefulWidget {
  final String roomId;
  final String modeRoom;

  const ChooseModeRoom({
    required this.modeRoom,
    required this.roomId,
    super.key,
  });

  @override
  ChooseModeRoomState createState() => ChooseModeRoomState();
}

class ChooseModeRoomState extends State<ChooseModeRoom> {
  late bool selectedParty;
  late bool selectHost;
  late bool selectMidParty;
  late bool select8seats;

  @override
  void initState() {
    if (widget.modeRoom == '1') {
      selectedParty = true;
      selectHost = false;
      selectMidParty = false;
      select8seats = false;
    } else if (widget.modeRoom == '2') {
      selectedParty = false;
      selectHost = false;
      select8seats = false;
      selectMidParty = true;
    } else if (widget.modeRoom == '8') {
      selectedParty = false;
      selectHost = false;
      select8seats = true;
      selectMidParty = false;
    } else {
      selectedParty = false;
      selectHost = true;
      selectMidParty = false;
      select8seats = false;
    }
    super.initState();
  }

  LayoutMode? layoutMode;

  List<String> tittleSeats = [
    StringManager.micMode12.tr(),
    StringManager.micMode16.tr(),
    StringManager.micMode9.tr(),
    StringManager.micMode8.tr(),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140.h,
      padding: context.paddingSymmetric(horizontal: 15),
      decoration: const BoxDecoration(
        color: ColorManager.black,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 46.h,
            width: double.maxFinite,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: 10.radiusCircular, topRight: 10.radiusCircular),
              color: ColorManager.transparent,
            ),
            child: Center(
              child: Text(
                StringManager.choosePreferableMicMode.tr(),
                style: context.bodyMedium
                    .size(13)
                    .w500
                    .colorExt(ColorManager.whiteColor),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InkWell(
                onTap: () async {
                  di<OnRoomBloc>().add(
                    ChangeModeRoomEvent(
                      roomId: widget.roomId,
                      roomMode: '2',
                      gameId: "",
                    ),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.w,
                  height: 35.h,
                  decoration: BoxDecoration(
                      borderRadius: 20.radius,
                      color: selectMidParty
                          ? ColorManager.textForgetColor
                          : ColorManager.transparent,
                      border: Border.all(color: ColorManager.white)),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    height: 35.h,
                    width: 115.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(tittleSeats[0],
                            style: context.bodyMedium.size(12).colorExt(
                                  selectMidParty
                                      ? ColorManager.white
                                      : ColorManager.white
                                          .withValues(alpha: (0.6)),
                                )),
                      ],
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: () async {
                  di<OnRoomBloc>().add(
                    ChangeModeRoomEvent(
                      roomId: widget.roomId,
                      roomMode: '1',
                      gameId: "",
                    ),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.w,
                  height: 35.h,
                  decoration: BoxDecoration(
                      borderRadius: 20.radius,
                      color: selectedParty
                          ? ColorManager.textForgetColor
                          : ColorManager.transparent,
                      border: Border.all(color: ColorManager.white)),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    height: 35.h,
                    width: 115.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          tittleSeats[1],
                          style: context.bodyMedium.size(12).colorExt(
                              selectedParty
                                  ? ColorManager.white
                                  : ColorManager.white
                                      .withValues(alpha: (0.6))),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          15.hBox,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InkWell(
                onTap: () async {
                  di<OnRoomBloc>().add(
                    ChangeModeRoomEvent(
                      roomId: widget.roomId,
                      roomMode: '0',
                      gameId: "",
                    ),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.w,
                  height: 35.h,
                  decoration: BoxDecoration(
                      borderRadius: 20.radius,
                      color: selectHost
                          ? ColorManager.textForgetColor
                          : ColorManager.transparent,
                      border: Border.all(color: ColorManager.white)),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    height: 35.h,
                    width: 115.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          tittleSeats[2],
                          style: context.bodyMedium.size(12).colorExt(selectHost
                              ? ColorManager.white
                              : ColorManager.white.withValues(alpha: (0.6))),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // InkWell(
              //   onTap: () async {
              //     di<OnRoomBloc>().add(
              //       ChangeModeRoomEvent(
              //         ownerId: widget.ownerId,
              //         roomMode: '8',
              //         gameId: "",
              //       ),
              //     );
              //     Navigator.pop(context);
              //   },
              //   child: Container(
              //     width: 100.w,
              //     height: 35.h,
              //     decoration: BoxDecoration(
              //       borderRadius: 20.radius,
              //       color: select8seats
              //           ? ColorManager.textForgetColor
              //           : ColorManager.transparent,
              //       border: Border.all(color: ColorManager.white),
              //     ),
              //     child: Container(
              //       padding: const EdgeInsets.all(5),
              //       height: 35.h,
              //       width: 115.w,
              //       decoration: BoxDecoration(
              //         borderRadius: BorderRadius.circular(8),
              //       ),
              //       child: Row(
              //         mainAxisAlignment: MainAxisAlignment.center,
              //         children: [
              //           Text(
              //             tittleSeats[3],
              //             style: context.bodyMedium.size(12).colorExt(
              //                   select8seats
              //                       ? ColorManager.white
              //                       : ColorManager.white
              //                           .withValues(alpha: (0.6)),
              //                 ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }
}
