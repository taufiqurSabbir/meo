import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/on_multiable_tab.dart';
import 'package:general/src/features/room/room.dart';
import 'show_lucky_banner_body_widget.dart';

class ShowLuckyBannerWidget extends StatefulWidget {
  final Map<String, dynamic> bannerLuckyBoxModel;
  const ShowLuckyBannerWidget({
    super.key,
    required this.bannerLuckyBoxModel,
  });

  @override
  State<ShowLuckyBannerWidget> createState() => _ShowLuckyBannerWidgetState();
}

class _ShowLuckyBannerWidgetState extends State<ShowLuckyBannerWidget>
    with TickerProviderStateMixin {
  Animation<Offset>? animationControllerPng;
  AnimationController? controllerEntroPng;

  @override
  void initState() {
    super.initState();

    controllerEntroPng = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    animationControllerPng = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: const Offset(1.0, 0.0), end: const Offset(0.0, 0.0))
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 1.5,
      ),
      TweenSequenceItem(
        tween: ConstantTween(const Offset(0.0, 0.0)), // Pause in center
        weight: 1.0,
      ),
      TweenSequenceItem(
        tween:
            Tween(begin: const Offset(0.0, 0.0), end: const Offset(-1.0, 0.0))
                .chain(CurveTween(curve: Curves.easeIn)),
        weight: 2.5,
      ),
    ]).animate(controllerEntroPng ?? AnimationController(vsync: this));
    controllerEntroPng?.forward().then((_) {
      try {
        removeLuckyBoxBanner('${widget.bannerLuckyBoxModel['ownerBoxUId']}');
      } catch (error) {
        Methods.printLog("❌ Error removing banner: $error");
      }
    });
  }

  @override
  void dispose() {
    controllerEntroPng?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: animationControllerPng!,
      child: MultiTapCard(
        onTap: () async {
          if (RoomData.instance.inRoom &&
              RoomData.instance.inRoom &&
              widget.bannerLuckyBoxModel["room"]['id'].toString() ==
                  RoomData.instance.room.id.toString()) {
            // Already in the same room → do nothing
            return;
          }

          await showDialog(
            context: navKey.currentContext!,
            builder: (ctx) => AlertDialog(
              title: Text('${StringManager.enterRoom2.tr()} ?'),
              content: Text(StringManager.areYouSureEnterRoom.tr()),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(navKey.currentContext!),
                  child: Text(
                    StringManager.no.tr(),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    if (LayoutPage.isKeepInRoom.value != true &&
                        RoomData.instance.inRoom == true) {
                      Navigator.pop(navKey.currentContext!);
                    }
                    Navigator.pop(navKey.currentContext!);

                    Methods().checkIfRoomHasPassword(
                      context: navKey.currentContext!,
                      isLive: widget.bannerLuckyBoxModel["room"]["room_type"].toString() == "live",
                      roomData: RoomEntity(
                        passwordStatus: widget.bannerLuckyBoxModel["room"]
                                ['is_password'] ??
                            false,
                        giftPrice: widget.bannerLuckyBoxModel["room"]
                                ['room_session']
                            .toString(),
                        ownerId: widget.bannerLuckyBoxModel["room"]
                            ['room_owner_id'],
                        id: int.parse(widget.bannerLuckyBoxModel["room"]['id']
                            .toString()),
                        name: widget.bannerLuckyBoxModel["room"]
                            ['room_name'],
                        cover: widget.bannerLuckyBoxModel["room"]['room_cover'],
                        roomBackground: widget.bannerLuckyBoxModel["room"]
                            ['room_background'],
                        mode: widget.bannerLuckyBoxModel["room"]['room_mode']
                            .toString(),
                        uuidOwnerRoom: widget.bannerLuckyBoxModel["room"]
                                ['uuid']
                            .toString(),
                      ),
                    );
                    LayoutPage.isKeepInRoom.value = false;
                  },
                  child: Text(
                    StringManager.yes.tr(),
                  ),
                ),
              ],
            ),
          );
        },
        child: ShowLuckyBannerBodyWidget(
          bannerLuckyBoxModel: widget.bannerLuckyBoxModel,
        ),
      ),
    );
  }
}
