import 'package:flutter/cupertino.dart';

import '../../../../chats.dart';

class GroupChatRow extends StatelessWidget {
  final GroupChatEntity userData;
  final bool isSendByMe;
  final bool isLastMessage;
  final bool? isErrorMessage;
  const GroupChatRow({
    super.key,
    required this.userData,
    required this.isSendByMe,
    required this.isLastMessage,
    required this.isErrorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        isLastMessage
            ? UserImage(
                image: userData.profile?.image ?? "",
                imageSize: 42.0.h,
              )
            : 10.wBox,
        if (isLastMessage) 10.wBox,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  Methods().userProfileNavigator(
                    context: context,
                    isPushAndRemoveUntil: false,
                    userId: '${userData.userId}',
                  );
                },
                child: Row(
                  children: [
                    GradientTextVip(
                      //userData.hasColorName ??
                      isVip: false,
                      text: userData.name ?? "",
                      textStyle: context.bodyMedium.copyWith(
                          color: ColorManager.blackColor,
                          fontWeight: FontWeight.w400,
                          fontSize: 14.sp),
                    ),
                    7.5.wBox,
                    if (userData.profile != null) ...[
                      userData.profile?.gender == 1
                          ? ImageWidget(
                              height: 18,
                              width: 18,
                              image: AssetsManager.mail,
                            )
                          : ImageWidget(
                              height: 18,
                              width: 18,
                              image: AssetsManager.female,
                            )
                    ],
                    5.wBox,
                    // (userData.level?.senderImage != null)
                    //     ? LevelContainer(
                    //         image: userData.level?.senderImage ?? "",
                    //         isSender: false,
                    //       )
                    //     : const SizedBox(),
                    // 5.wBox,
                    // (userData.level?.receiverImage != null)
                    //     ? LevelContainer(
                    //         image: userData.level?.receiverImage ?? "",
                    //         isSender: true,
                    //       )
                    //     : const SizedBox(),
                  ],
                ),
              ),
              5.hBox,
              userData.groupImage != null &&
                      (userData.groupImage ?? '').isNotEmpty &&
                      (userData.groupMessage ?? '').split(':')[0] ==
                          'share_reel'
                  ? GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Routes.reelsScreen,
                          arguments: userData.groupMessage?.split(':')[3] ?? '',
                        );
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: isSendByMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  color: isSendByMe
                                      ? ColorManager.myColorMessageChat
                                      : ColorManager.white,
                                  borderRadius: isSendByMe
                                      ? 10.radius.copyWith(
                                          bottomRight: 0.radiusCircular)
                                      : 10.radius.copyWith(
                                          bottomLeft: 0.radiusCircular),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    ImageViewWidget(
                                      height: 150.h,
                                      width: ScreenUtil().screenWidth / 1.80,
                                      url: userData.groupImage ?? '',
                                      boxFit: BoxFit.cover,
                                    ),
                                    10.hBox,
                                    Padding(
                                      padding: context.paddingAll(8),
                                      child: TextWidget(
                                        StringManager.reelDescription.tr(),
                                        style: context.bodyMedium.w500.colorExt(
                                            isSendByMe
                                                ? ColorManager.whiteColor
                                                    .withValues(alpha: (0.7))
                                                : ColorManager.blackColor
                                                    .withValues(alpha: (0.6))),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: isSendByMe
                            ? ColorManager.primary
                            : ColorManager.white,
                        borderRadius: isSendByMe
                            ? 10.radius.copyWith(bottomRight: 0.radiusCircular)
                            : 10.radius.copyWith(bottomLeft: 0.radiusCircular),
                      ),
                      // padding: context.paddingOnly(bottom: 10, top: 10, start: 10, end: 10),
                      constraints: BoxConstraints(
                        maxWidth: 250.w,
                        minWidth: 1.w,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (userData.replay != null)
                            ClipRRect(
                              borderRadius: 0.radius.copyWith(
                                  topLeft: 10.radiusCircular,
                                  topRight: 10.radiusCircular),
                              child: _ReplayWidget(
                                entity: userData,
                                isMe: isSendByMe,
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: 250.w,
                                minWidth: 1.w,
                              ),
                              child: TextWidget(
                                isTranslate: false,
                                userData.groupMessage ?? "",
                                overflow: TextOverflow.clip,
                                style: context.bodyLarge.copyWith(
                                  fontSize: 14.sp,
                                  color: isSendByMe
                                      ? ColorManager.whiteColor
                                      : ColorManager.blackColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
            ],
          ),
        ),
        if (isErrorMessage == true)
          const Icon(
            Icons.error,
            color: Colors.red,
          )
      ],
    );
  }
}

class _ReplayWidget extends StatelessWidget {
  const _ReplayWidget({
    required this.entity,
    required this.isMe,
  });

  final GroupChatEntity entity;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Container(
        decoration: BoxDecoration(
          color: isMe
              ? ColorManager.primary
              : ColorManager.primary.withValues(alpha: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 4.w,
              decoration: BoxDecoration(
                color: isMe ? ColorManager.primary : ColorManager.primary,
              ),
            ),
            10.wBox,
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          context.paddingOnly(top: 6.5, end: 6.5, bottom: 6.5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextWidget(
                            Methods.isMe('${entity.replay?.userId}')
                                ? StringManager.you.tr()
                                : entity.replay?.name ?? '',
                            isTranslate: false,
                            style: context.bodyMedium.w500.size(15).colorExt(
                                  isMe
                                      ? ColorManager.whiteColor
                                      : ColorManager.whiteColor,
                                ),
                          ),
                          2.5.hBox,
                          (entity.replay?.groupImage ?? '') != ""
                              ? Row(
                                  children: [
                                    Icon(
                                      CupertinoIcons.photo,
                                      size: 14.h,
                                      color: ColorManager.white,
                                    ),
                                    3.5.wBox,
                                    TextWidget(
                                      StringManager.photo.tr(),
                                      style: context.bodyMedium
                                          .size(15)
                                          .colorExt(ColorManager.whiteColor
                                            ..withValues(alpha: (0.4))),
                                    ),
                                  ],
                                )
                              : TextWidget(
                                  entity.replay?.groupMessage ?? "",
                                  maxLines: 2,
                                  isTranslate: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.bodyMedium.size(15).colorExt(
                                        ColorManager.whiteColor
                                          ..withValues(alpha: (0.6)),
                                      ),
                                ),
                        ],
                      ),
                    ),
                  ),
                  5.wBox,
                  if ((entity.replay?.groupImage ?? '') != "")
                    ImageViewWidget(
                      height: 60.h,
                      width: 55.w,
                      url: entity.replay?.groupImage ?? '',
                      boxFit: BoxFit.cover,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
