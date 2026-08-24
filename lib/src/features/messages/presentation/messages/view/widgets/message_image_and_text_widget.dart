part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _MessageImageAndTextWidget extends StatelessWidget {
  const _MessageImageAndTextWidget({
    required this.entity,
    required this.params,
    required this.isLastMessage,
  });

  final MessagesEntity entity;
  final MessagesParameter params;
  final bool isLastMessage;

  @override
  Widget build(BuildContext context) {
    final bool isMe = Methods.isMe('${entity.userId}');
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.reelsScreen,
          arguments: entity.message?.split(':')[3] ?? '',
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          !isMe && isLastMessage
              ? ImageViewWidget(
                  url: params.image,
                  height: 45,
                  width: 45,
                  radius: 25,
                )
              : 10.wBox,
          if (!isMe && isLastMessage) 10.wBox,
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: isMe
                      ? ColorManager.myColorMessageChat
                      : ColorManager.white,
                  borderRadius: !isMe && isLastMessage
                      ? 10.radius.copyWith(bottomLeft: 0.radiusCircular)
                      : isMe && isLastMessage
                          ? 10.radius.copyWith(bottomRight: 0.radiusCircular)
                          : 10.radius,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ImageViewWidget(
                      height: 150.h,
                      width: ScreenUtil().screenWidth / 1.80,
                      url: entity.albums?.file ?? '',
                      boxFit: BoxFit.cover,
                    ),
                    10.hBox,
                    Padding(
                      padding: context.paddingOnly(end: 5),
                      child: TextWidget(
                        StringManager.reelDescription.tr(),
                        style: context.bodyMedium.w500.colorExt(isMe
                            ? ColorManager.whiteColor.withValues(alpha: (0.7))
                            : ColorManager.blackColor.withValues(alpha: (0.6))),
                      ),
                    ),
                    10.hBox,
                    _SeenWidget(entity: entity),
                    10.hBox,
                  ],
                ),
              ),
              entity.reacts == null
                  ? const SizedBox.shrink()
                  : _EmojisWidget(isMe: isMe),
            ],
          ),
          if (isMe && isLastMessage) 10.wBox,
          isMe && isLastMessage
              ? ImageViewWidget(
                  url: MyDataModel.getInstance().profile?.image ?? '',
                  height: 45,
                  width: 45,
                  radius: 25,
                )
              : 10.wBox,
        ],
      ),
    );
  }
}
