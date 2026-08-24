part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _SeenWidget extends StatelessWidget {
  const _SeenWidget({required this.entity});
  final MessagesEntity entity;

  @override
  Widget build(BuildContext context) {
    final bool isMe = Methods.isMe('${entity.userId}');
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [

        TextWidget(
          entity.createdAt ?? "",
          style: context.bodySmall.w500.colorExt(isMe?ColorManager.whiteColor.withValues(alpha: (0.7 )):ColorManager.black.withValues(alpha: (0.6 ))),
        ),
        if (Methods.isMe('${entity.userId}')) ...[
          5.wBox,
          if (entity.status == 'sended') ...{
            Icon(
              Icons.done,
              size: 16.h,
              color: ColorManager.white.withValues(alpha: (0.5 )),
            ),
          } else if (entity.status == 'received') ...{
            Icon(
              Icons.done_all,
              size: 16.h,
              color: ColorManager.white,
            ),
          } else ...{
            Icon(
              Icons.done_all,
              size: 16.h,
              color: ColorManager.white,
            )
          },
        ],
        5.wBox,
      ],
    );
  }
}
