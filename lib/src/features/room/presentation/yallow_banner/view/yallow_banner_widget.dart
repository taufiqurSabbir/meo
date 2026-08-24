import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/on_multiable_tab.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/room/presentation/yallow_banner/controller/controller.dart';
import 'package:general/src/features/room/room.dart';
import 'dart:ui' as ui;

class ShowYallowBannerWidget extends StatefulWidget {
  final UserEntity? senderYallowBanner;

  const ShowYallowBannerWidget({
    super.key,
    this.senderYallowBanner,
  });

  @override
  State<ShowYallowBannerWidget> createState() => _ShowYallowBannerWidgetState();
}

class _ShowYallowBannerWidgetState extends State<ShowYallowBannerWidget>
    with TickerProviderStateMixin {
  AnimationController? yellowBannerController;
  Animation<Offset>? offsetAnimationYellowBanner;

  @override
  void initState() {
    super.initState();

    yellowBannerController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    offsetAnimationYellowBanner = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: const Offset(0.0, 0.0),
    ).animate(CurvedAnimation(
      parent: yellowBannerController!,
      curve: Curves.easeOut,
    ));

    // Run slide-in
    yellowBannerController?.forward();
  }

  void _closeBanner() {
    if (mounted) {
      yellowBannerController?.reverse().then((_) {
        YallowBannerController().closeBanner();
      });
    }
  }

  @override
  void dispose() {
    yellowBannerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: SlideTransition(
        position: offsetAnimationYellowBanner!,
        child: MultiTapCard(
          onTap: () async {
            if (RoomData.instance.inRoom &&
                YallowBannerController().roomData?.id ==
                    RoomData.instance.room.id) {
              return; // Already in same room
            }

            await showDialog(
              context: navKey.currentContext!,
              builder: (ctx) => AlertDialog(
                title: Text('${StringManager.enterRoom2.tr()} ?'),
                content: Text(StringManager.areYouSureEnterRoom.tr()),
                actions: [
                  TextButton(
                    onPressed: () => navKey.currentContext!.popRoute(),
                    child: Text(StringManager.no.tr()),
                  ),
                  TextButton(
                    onPressed: () {
                      if (RoomData.instance.inRoom) {
                        if (LayoutPage.isKeepInRoom.value != true) {
                          navKey.currentContext!.popRoute();
                        }
                        navKey.currentContext!.popRoute();
                      } else {
                        navKey.currentContext!.popRoute();
                      }

                      Methods().checkIfRoomHasPassword(
                        context: navKey.currentContext!,
                        roomData: YallowBannerController().roomData ??
                            const RoomEntity(),
                      );
                    },
                    child: Text(StringManager.yes.tr()),
                  ),
                ],
              ),
            );
          },
          child: SizedBox(
            height: 45.h,
            child: Stack(
              children: [
                ShowSVGA(
                  svgaAssetPath: AssetsManager.yallowBanner,
                  fit: BoxFit.cover,
                  width: ScreenUtil().screenWidth,
                ),
                Row(
                  children: [
                    // User Image
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ColorManager.white,
                            width: 1,
                          ),
                        ),
                        child: UserImage(
                          frameSize: 0,
                          imageSize: 30,
                          borderRadius: BorderRadius.circular(20.r),
                          image: YallowBannerController()
                                  .senderData
                                  ?.profile
                                  ?.image ??
                              "",
                        ),
                      ),
                    ),

                    // Sender name
                    Text(
                      "${YallowBannerController().senderData?.name ?? ''}: ",
                      style: context.bodyMedium
                          .size(14)
                          .w600
                          .colorExt(ColorManager.white)
                          .copyWith(
                            decoration: TextDecoration.none,
                          ),
                    ),

                    // Scrolling text
                    Expanded(
                      child: TextScroll(
                        YallowBannerController().message,
                        textDirection: ui.TextDirection.ltr,
                        mode: TextScrollMode.endless,
                        velocity:
                            const Velocity(pixelsPerSecond: Offset(70, 0)),
                        delayBefore: const Duration(milliseconds: 500),
                        pauseBetween: const Duration(seconds: 1),
                        style: context.bodyMedium
                            .size(15)
                            .w600
                            .colorExt(ColorManager.white)
                            .copyWith(
                              decoration: TextDecoration.none,
                            ),
                      ),
                    ),

                    // Close Button
                    IconButton.outlined(
                      onPressed: _closeBanner,
                      style: IconButton.styleFrom(
                          padding: context.paddingZero(),
                          minimumSize: Size(27.5.w, 27.5.h),
                          side: const BorderSide(color: ColorManager.white)),
                      icon: const Icon(Icons.close,
                          color: ColorManager.white, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
