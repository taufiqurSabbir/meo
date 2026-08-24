import 'dart:ui' as ui;
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/on_multiable_tab.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/gift_bloc/gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/lucky_gift/lucky_candy.dart';
import 'package:general/src/features/room/presentation/manager/alpha_gift_manager/alpha_gift_manager_bloc.dart';
import 'package:general/src/features/room/presentation/manager/alpha_gift_manager/alpha_gift_manager_event.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class LiveExitDialog extends StatefulWidget {
  final EnterRoomModel roomData;
  final MyDataModel myDataModel;

  const LiveExitDialog({
    required this.roomData,
    required this.myDataModel,
    super.key,
  });

  @override
  LiveExitDialogState createState() => LiveExitDialogState();
}

class LiveExitDialogState extends State<LiveExitDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _firstWidgetAnimation;
  late Animation<Offset> _secondWidgetAnimation;

  DateTime? lastTapTime;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _firstWidgetAnimation = Tween<Offset>(
      begin: const Offset(0, -1.8), // From top
      end: const Offset(0, -0.8), // Just above center
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _secondWidgetAnimation = Tween<Offset>(
      begin: const Offset(0, 1.8), // From bottom
      end: const Offset(0, 0.8), // Just below center
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
      },
      child: Container(
        width: MediaQuery.sizeOf(context).width,
        height: MediaQuery.sizeOf(context).height,
        color: ColorManager.transparent,
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SlideTransition(
                position: _firstWidgetAnimation,
                child: MultiTapCard(
                  onTap: () {
                    MainController.streamType.value = 'single_live';
                    MainController.streamType.notifyListeners();
                    ShowEntroWidget.showEntro.value = null;
                    di<GiftBloc>().add(
                      const ShowGiftsEvent(
                        isShowGift: false,
                        pathGift: '',
                        giftType: ShowGiftType.svga,
                      ),
                    );
                    di<AlphaGiftManagerBloc>().add(const EndAlphaGift());
                    GiftController().normalGiftsToShow.clear();
                    di<LuckyGiftAnaimationManagerBloc>()
                        .add(const InitLuckyGiftAnaimationManagerEvent());
                    LuckyCandyState()
                        .endAllLuckyGift(context: navKey.currentState!.context);
                    SuperBoomController.superBoomVideo.value = "";
                    LayoutPage.isKeepInRoom.value = true;
                    Navigator.pop(navKey.currentState!.context);
                    Navigator.pop(navKey.currentState!.context);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: context.paddingAll(15),
                        decoration: BoxDecoration(
                          color: ColorManager.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          AssetsManager.miniRoomIcon,
                          height: 47.h,
                          width: 47.w,
                          color: ColorManager.white,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          StringManager.keep.tr(),
                          style: context.bodyMedium.size(16).w600.colorExt(
                                ColorManager.whiteColor,
                              ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              SlideTransition(
                position: _secondWidgetAnimation,
                child: MultiTapCard(
                  onTap: () async {
                    di<HomeBloc>().add(const FetchLiveRoomsEvent(
                      isFirstPage: true,
                    ));
                    di<HomeBloc>()
                        .add(const ChangeCurrentIndexEvent(currentIndex: 1));
                    Methods().exitFromRoom(
                      RoomData.instance.room.ownerId.toString(),
                      RoomData.instance.room.id ?? 0,
                      navKey.currentState!.context,
                      callback: () {
                        SuperBoomController.superBoomVideo.value = "";
                        ShowEntroWidget.showEntro.value = null;
                        Navigator.popUntil(
                          navKey.currentState!.context,
                          (route) => route.settings.name == Routes.layout,
                        );
                      },
                    ).then((v) {
                      Future.delayed(const Duration(milliseconds: 500), () {
                        di<HomeBloc>().add(
                            const ChangeCurrentIndexEvent(currentIndex: 2));
                      });
                    });
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: context.paddingAll(15),
                        decoration: BoxDecoration(
                          color: ColorManager.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          AssetsManager.exitRoomIcon,
                          height: 47.h,
                          width: 47.w,
                          color: ColorManager.white,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          StringManager.exit.tr(),
                          style: context.bodyMedium.size(16).w600.colorExt(
                                ColorManager.whiteColor,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
