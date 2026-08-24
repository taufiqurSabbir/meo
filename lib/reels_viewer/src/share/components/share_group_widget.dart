part of 'package:general/reels_viewer/src/share/share_internel_screen.dart';

class _ShareGroupWidget extends StatelessWidget {
  const _ShareGroupWidget({
    required this.reel,
    required this.message,
  });

  final String message;
  final ReelsEntity reel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingOnly(start: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringManager.all.tr(),
            style:
                context.bodyMedium.colorExt(ColorManager.blackColor).size(15).bold,
          ),
          10.hBox,
          Row(
            children: [
              Row(
                children: [
                  Container(
                    height: 55.h,
                    width: 55.w,
                    decoration: BoxDecoration(
                      borderRadius: 50.radius,
                      gradient: const LinearGradient(
                        colors: ColorManager.roomDialogGradient,
                      ),
                    ),
                    child: Center(
                        child: Image.asset(
                      AssetsManager.iconShareGroupChat,
                      scale: 5,
                    )),
                  ),
                  10.wBox,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StringManager.groupChat.tr(),
                        style:  context.bodyMedium.bold.colorExt( ColorManager.blackColor),
                      ),
                      6.hBox,
                      Text(
                        '${StringManager.youWillSpend.tr()} 0/${StringManager.coins.tr().toLowerCase()}',
                        style: context.bodyMedium.bold.colorExt(ColorManager.orange),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              MainButton(
                onTap: () {
                  di<GroupMassageBloc>().add(PostGroupChatEvent(
                    message: message,
                    url: reel.subFrame,
                  ));
                },
                title: StringManager.share.tr(),
                height: 40.h,
                buttonColor: ColorManager.primary,
                width: 100.w,
              ),
              20.wBox,
            ],
          ),
        ],
      ),
    );
  }
}
