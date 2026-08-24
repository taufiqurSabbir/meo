import 'package:general/src/features/room/data/model/enter_room_model.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import '../../../../../core/index.dart';

bool muteAllRoomVisitor = false;
int speakerCurrentRoomId = 0;

class SpeakerButton extends StatefulWidget {
  const SpeakerButton({
    super.key,
    required this.roomData,
  });
  final EnterRoomModel roomData;
  @override
  State<SpeakerButton> createState() => _SpeakerButtonState();
}

class _SpeakerButtonState extends State<SpeakerButton> {
  @override
  void initState() {
    super.initState();
    if (speakerCurrentRoomId != widget.roomData.id) {
      speakerCurrentRoomId = widget.roomData.id ?? 0;
      muteAllRoomVisitor = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (muteAllRoomVisitor) {
          ZegoExpressEngine.instance.muteAllPlayStreamAudio(false);
        } else {
          ZegoExpressEngine.instance.muteAllPlayStreamAudio(true);
        }
        setState(() {
          muteAllRoomVisitor = !muteAllRoomVisitor;
          speakerCurrentRoomId = widget.roomData.id ?? 0;
        });
      },
      child: Container(
        padding: context.paddingAll(5),
        margin: context.paddingOnly(top: 5),
        width: 90.w,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: context.paddingAll(9),
              decoration: BoxDecoration(
                  color: ColorManager.white.withValues(alpha: 0.1),
                  borderRadius: 30.radius),
              child: Image.asset(
                muteAllRoomVisitor
                    ? AssetsManager.volumeOff
                    : AssetsManager.volume,
                width: 30.w,
                height: 30.h,
                color: ColorManager.white,
              ),
            ),
            5.hBox,
            Text(
              muteAllRoomVisitor
                  ? StringManager.turnOnSound.tr()
                  : StringManager.turnOffSound.tr(),
              style: context.bodySmall
                  .colorExt(ColorManager.whiteColor)
                  .copyWith(fontSize: 12.sp),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
