part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _MessageTextWidget extends StatelessWidget {
  const _MessageTextWidget({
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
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
        Expanded(
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IntrinsicWidth(
                    child: Container(
                      clipBehavior: Clip.hardEdge,
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: !isMe && isLastMessage
                            ? 10.radius.copyWith(bottomLeft: 0.radiusCircular)
                            : isMe && isLastMessage
                                ? 10
                                    .radius
                                    .copyWith(bottomRight: 0.radiusCircular)
                                : 10.radius,
                        color: isMe ? ColorManager.primary : ColorManager.white,
                      ),
                      child: Column(
                        crossAxisAlignment: isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.end,
                        children: [
                          if (entity.replay != null)
                            _ReplayWidget(
                              entity: entity,
                              isMe: isMe,
                              params: params,
                            ),
                          Container(
                            padding: context.paddingSymmetric(
                                vertical: 7.5, horizontal: 10),
                            decoration: BoxDecoration(
                              borderRadius: entity.replay == null
                                  ? 4.radius
                                  : BorderRadius.only(
                                      bottomLeft: 6.radiusCircular,
                                      bottomRight: 5.radiusCircular,
                                    ),
                              color: isMe
                                  ? ColorManager.primary
                                  : ColorManager.white,
                            ),
                            child: (entity.message ?? '').length >= 20
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        entity.message ?? "",
                                        style: context.bodyMedium
                                            .size(16)
                                            .colorExt(isMe
                                                ? ColorManager.whiteColor
                                                : ColorManager.blackColor),
                                      ),
                                      5.hBox,
                                      _SeenWidget(entity: entity),
                                    ],
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        entity.message ?? "",
                                        style: context.bodyMedium
                                            .size(16)
                                            .colorExt(isMe
                                                ? ColorManager.whiteColor
                                                : ColorManager.blackColor),
                                      ),
                                      5.wBox,
                                      _SeenWidget(entity: entity),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  entity.reacts == null
                      ? const SizedBox.shrink()
                      : _EmojisWidget(isMe: isMe),
                ],
              ),
            ],
          ),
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
    );
  }
}
