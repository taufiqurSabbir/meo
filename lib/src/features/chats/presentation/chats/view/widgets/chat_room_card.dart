import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/messages/messages.dart' as messages;

class ChatRoomCard extends StatelessWidget {
  final bool isMe;
  final messages.UserChatEntity userChatEntity;
  final void Function()? onTap;
  final void Function()? onLongPress;
  final bool isLoading;

  const ChatRoomCard({
    super.key,
    required this.isMe,
    required this.userChatEntity,
    required this.onTap,
    required this.onLongPress,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      //    decoration: BoxDecoration(
      //      borderRadius: 10.radius,
      // //     color: ColorManager.white
      //    ),
      padding: context.paddingSymmetric(horizontal: 5, vertical: 2),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: 6.radius,
        child: SizedBox(
          height: 70.h,
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  bottomDailog(
                    context: context,
                    widget: Scaffold(
                      backgroundColor: ColorManager.white,
                      appBar: const AppBarWidget(
                        title: '',
                      ),
                      body: InteractiveViewer(
                        child: Container(
                          height: MediaQuery.sizeOf(context).height,
                          width: MediaQuery.sizeOf(context).width,
                          padding: context.paddingAll(10),
                          child: ImageViewWidget(
                            url: EndPoints.getImage(userChatEntity.image),
                            height: MediaQuery.sizeOf(context).height,
                            width: MediaQuery.sizeOf(context).width,
                            boxFit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  height: 60.h,
                  child: Stack(
                    alignment: AlignmentDirectional.bottomCenter,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.topCenter,
                        child: UserImage(
                          image: userChatEntity.image,
                          imageSize: 60.h,
                        ),
                      ),
                      if (userChatEntity.inRoom)
                        Container(
                          padding: context.paddingSymmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                              color: ColorManager.primary,
                              borderRadius: 20.radius,
                              border: Border.all(
                                  color: ColorManager.white, width: 0.5)),
                          child: ShowSVGA(
                            svgaAssetPath: AssetsManager.visitorCounterWhite,
                            height: 14.h,
                            width: 20.w,
                          ),
                        ),
                      if (userChatEntity.unreadMessage != 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            margin: context.paddingOnly(top: 0),
                            padding: context.paddingAll(5),
                            // width: 18.w,
                            // height: 18.w,
                            decoration: BoxDecoration(
                                color: ColorManager.redAccount,
                                border: Border.all(color: ColorManager.white),
                                shape: BoxShape.circle),
                            child: Center(
                              child: TextWidget(
                                '${userChatEntity.unreadMessage}',
                                style: context.bodySmall
                                    .colorExt(ColorManager.whiteColor)
                                    .copyWith(fontSize: 9.sp),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                    ],
                  ),
                ),
              ),
              10.wBox,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GradientTextVip(
                      text: userChatEntity.name,
                      textStyle: context.bodyLarge
                          .colorExt(
                            ColorManager.blackColor,
                          )
                          .w500,
                      isVip: userChatEntity.hasColorName,
                      width: ScreenUtil().screenWidth * 0.5,
                      textOverflow: TextOverflow.ellipsis,
                    ),
                    5.hBox,
                    if (userChatEntity.lastMessage.receiverDeleted == true ||
                        userChatEntity.lastMessage.senderDeleted == true) ...{
                      Row(
                        mainAxisAlignment:
                            Methods.isMe('${userChatEntity.userId}')
                                ? MainAxisAlignment.end
                                : MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!Methods.isMe('${userChatEntity.userId}'))
                            Icon(
                              Icons.do_disturb,
                              color: ColorManager.grey,
                              size: 20.h,
                            ),
                          if (!Methods.isMe('${userChatEntity.userId}'))
                            10.wBox,
                          FittedBox(
                            child: !Methods.isMe('${userChatEntity.userId}')
                                ? TextWidget(
                                    StringManager.deletedThisMessage.tr(),
                                    style: context.bodyMedium
                                        .colorExt(ColorManager.greyTextColor),
                                  )
                                : TextWidget(
                                    StringManager.messageWasDeleted.tr(),
                                    style: context.bodyMedium
                                        .colorExt(ColorManager.blackColor),
                                  ),
                          ),
                          if (Methods.isMe('${userChatEntity.userId}')) 10.wBox,
                          if (Methods.isMe('${userChatEntity.userId}'))
                            Icon(
                              Icons.do_disturb,
                              color: ColorManager.black,
                              size: 20.h,
                            ),
                        ],
                      ),
                    } else ...{
                      Row(
                        children: [
                          if (isMe)
                            Row(
                              children: [
                                SeenWidget(
                                  seen: userChatEntity.lastMessage.status ?? "",
                                ),
                                if (userChatEntity.lastMessage.type !=
                                    'message') ...[
                                  5.wBox,
                                  TextWidget(
                                    '${StringManager.you.tr()}: ',
                                    style: context.bodyMedium
                                        .colorExt(ColorManager.greyTextColor),
                                  ),
                                ],
                              ],
                            ),
                          Expanded(
                            child: MessageIconType(
                              type: userChatEntity.lastMessage.type ?? "",
                              message: userChatEntity.lastMessage.message ?? "",
                            ),
                          ),
                        ],
                      ),
                    }
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextWidget('${userChatEntity.lastMessage.time}',
                      style: context.bodyMedium
                          .colorExt(ColorManager.lightBlackChat)),
                  // if (userChatEntity.unreadMessage != 0)
                  //   Container(
                  //     margin: context.paddingOnly(top: 5),
                  //     padding: context.paddingAll(5),
                  //     // width: 18.w,
                  //     // height: 18.w,
                  //     decoration: const BoxDecoration(
                  //       color: ColorManager.indicatorColor,
                  //       shape: BoxShape.circle
                  //     ),
                  //     child: Center(
                  //       child: TextWidget(
                  //         '${userChatEntity.unreadMessage}',
                  //         style: context.bodySmall
                  //             .colorExt(ColorManager.white)
                  //             .copyWith(fontSize: 9.sp),
                  //         textAlign: TextAlign.center,
                  //       ),
                  //     ),
                  //   )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
