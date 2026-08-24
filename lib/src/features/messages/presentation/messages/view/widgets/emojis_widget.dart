part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _EmojisWidget extends StatelessWidget {
  const _EmojisWidget({required this.isMe});

  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      start: isMe ? 5.w : null,
      end: !isMe ? 5.w : null,
      bottom: -17.5.h,
      child: Container(
        width: (ReactController.instance.emojis.length) > 1
            ? 25.w * ((ReactController.instance.emojis.length) + 0.25)
            : 25.w * (ReactController.instance.emojis.length),
        height: 25.h,
        decoration: BoxDecoration(
          color: ColorManager.white,
          borderRadius: 15.radius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < (ReactController.instance.emojis.length); i++)
              Image.asset(
                ReactController.instance.emojis[i].assetImage,
                scale: 30,
              ),
            (ReactController.instance.emojis.length) > 1
                ? 3.wBox
                : const SizedBox.shrink(),
            (ReactController.instance.emojis.length) > 1
                ? TextWidget(
                    "${ReactController.instance.emojis.length}",
                    style: context.bodyMedium,
                  )
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
