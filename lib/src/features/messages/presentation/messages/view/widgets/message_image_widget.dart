part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _MessageImageWidget extends StatefulWidget {
  const _MessageImageWidget({
    required this.entity,
    required this.params,
    required this.isLastMessage,
  });

  final MessagesEntity entity;
  final MessagesParameter params;
  final bool isLastMessage;

  @override
  State<_MessageImageWidget> createState() => MessageImageWidgetState();
}

class MessageImageWidgetState extends State<_MessageImageWidget> {
  static ValueNotifier<Map<int, double>> imageProgressNotifier =
      ValueNotifier({});
  static int imageMessageId = 0;

  @override
  Widget build(BuildContext context) {
    final bool isMe = Methods.isMe('${widget.entity.userId}');
    return GestureDetector(
      onTap: () {
        bottomDailog(
          context: context,
          widget: Scaffold(
            backgroundColor: ColorManager.black,
            appBar: const AppBarWidget(
              title: '',
            ),
            body: InteractiveViewer(
              child: Container(
                height: MediaQuery.sizeOf(context).height,
                width: MediaQuery.sizeOf(context).width,
                padding: context.paddingAll(10),
                child: widget.entity.albums?.isLocal ?? false
                    ? Image.file(
                        File('${widget.entity.albums?.file}'),
                        fit: BoxFit.contain,
                      )
                    : ImageViewWidget(
                        url:
                            EndPoints.getImage('${widget.entity.albums?.file}'),
                        height: MediaQuery.sizeOf(context).height,
                        width: MediaQuery.sizeOf(context).width,
                        boxFit: BoxFit.contain,
                      ),
              ),
            ),
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          !isMe && widget.isLastMessage
              ? ImageViewWidget(
                  url: widget.params.image,
                  height: 45,
                  width: 45,
                  radius: 25,
                )
              : 10.wBox,
          if (!isMe && widget.isLastMessage) 10.wBox,
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: isMe ? ColorManager.primary : ColorManager.white,
                  borderRadius: !isMe && widget.isLastMessage
                      ? 10.radius.copyWith(bottomLeft: 0.radiusCircular)
                      : isMe && widget.isLastMessage
                          ? 10.radius.copyWith(bottomRight: 0.radiusCircular)
                          : 10.radius,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (widget.entity.albums != null) ...[
                      if (widget.entity.albums?.isLocal == true)
                        Image.file(
                          File(widget.entity.albums?.file ?? ''),
                          height: 150.h,
                          width: ScreenUtil().screenWidth / 1.80,
                          fit: BoxFit.cover,
                        )
                      else
                        ImageViewWidget(
                          height: 150.h,
                          width: ScreenUtil().screenWidth / 1.80,
                          url: widget.entity.albums?.file ?? '',
                          boxFit: BoxFit.cover,
                        ),
                    ],
                    10.hBox,
                    _SeenWidget(entity: widget.entity),
                    10.hBox,
                  ],
                ),
              ),

              Positioned(
                bottom: 5,
                right: isMe ? null : 5,
                left: isMe ? 5 : null,
                child: ValueListenableBuilder<Map<int, double>>(
                  valueListenable:
                      MessageImageWidgetState.imageProgressNotifier,
                  builder: (context, progressMap, _) {
                    final progress = progressMap[imageMessageId] ?? 1.0;

                    final shouldShowLoader =
                        progressMap.containsKey(imageMessageId) &&
                            widget.isLastMessage == true &&
                            progress < 1.0 &&
                            progress > 0.0;


                    if (shouldShowLoader) {
                      return Container(
                        height: 26,
                        width: 26,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 2.5,
                          backgroundColor: Colors.transparent,
                          color: Colors.white,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),

              // ✅ Small progress indicator
//               Positioned(
//                 bottom: 5,
//                 right: !isMe ? 5 : null,
//                 left: !isMe ? null : 5,
//                 child: ValueListenableBuilder<Map<int, double>>(
//                   valueListenable:
//                       MessageImageWidgetState.imageProgressNotifier,
//                   builder: (context, progressMap, _) {
//                     final progress = progressMap[imageMessageId] ?? 1.0;
//
//                     Methods.printLog('progressMap keys: ${progressMap} ');
//                     Methods.printLog('widget.entity.id: ${imageMessageId} ');
// //make good condition to make for the item in the map only
//                     if (progress >= 1.0&& imageMessageId!=widget.entity.id) {
//                       return const SizedBox.shrink();
//                     }
//
//                     return Container(
//                       height: 26,
//                       width: 26,
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: Colors.black.withOpacity(0.6),
//                         shape: BoxShape.circle,
//                       ),
//                       child: CircularProgressIndicator(
//                         value: progress,
//                         strokeWidth: 2.5,
//                         backgroundColor: Colors.transparent,
//                         color: Colors.white,
//                       ),
//                     );
//                   },
//                 ),
//               ),

              if (widget.entity.reacts != null) _EmojisWidget(isMe: isMe),
            ],
          ),
          if (isMe && widget.isLastMessage) 10.wBox,
          isMe && widget.isLastMessage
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
