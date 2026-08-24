part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _CardMessageBody extends StatelessWidget {
  const _CardMessageBody({
    required this.entity,
    required this.params,
    required this.isLastMessage,
  });
  final MessagesEntity entity;
  final MessagesParameter params;
  final bool isLastMessage;
  @override
  Widget build(BuildContext context) {
    final isLoading = di<SendMessagesBloc>().state.reqState.isLoading;
    ReactController.instance.createEmojisList(entity);
    return GestureDetector(
      onTap: isLoading ? null : () => _onTap(),
      onLongPress: isLoading ? null : () => _onLongPress(),
      onLongPressEnd: isLoading ? null : (_) => _onLongPressEnd(_, context),
      behavior: HitTestBehavior.translucent,

      child: Container(
        clipBehavior: Clip.none,
        color: di<ToggleAppBarBloc>()
                    .state
                    .messageSelectionMap[entity.id]
                    ?.isSelected ==
                true
            ? Methods.isMe('${entity.userId}')
                ? ColorManager.grey.withValues(alpha: (0.3))
                : ColorManager.secondaryColor.withValues(alpha: (0.3))
            : ColorManager.transparent,
        child: entity.type == "img"||entity.type == "gif"
            ? entity.message != null && entity.message!.isNotEmpty
                ? _MessageImageAndTextWidget(
                    entity: entity,
                    params: params,
                    isLastMessage: isLastMessage,
                  )
                : _MessageImageWidget(
                    entity: entity,
                    params: params,
                    isLastMessage: isLastMessage,
                  )
            : entity.type == "voice"
                ? _MessageVoiceWidget(
                    entity: entity,
                    params: params,
                    isLastMessage: isLastMessage,
                  )
                : entity.type == "video"
                    ? _MessageVideoWidget(
                        entity: entity,
                        params: params,
                        isLastMessage: isLastMessage,
                      )
                    : entity.type == "CP"
                        ? CpMessage(
                            isLastMessage: isLastMessage,
                            image: params.image,
                            messageStatus: entity.status ?? "",
                            replay: entity.replay,
                            userId: entity.userId.toString(),
                            message: entity.message.toString(),
                            messageId: entity.id.toString(),
                            createdAt: entity.createdAt ?? "",
                          )
                        : _MessageTextWidget(
                            entity: entity,
                            params: params,
                            isLastMessage: isLastMessage,
                          ),
      ),
    );
  }

  void _onTap() {
    if (di<ToggleAppBarBloc>().state.counter > 0) {
      di<ToggleAppBarBloc>().add(
        SelectedMessagesEvent(
          messageId: '${entity.id}',
          message: '${entity.message}',
          url: entity.albums?.file == ''
              ? ''
              : EndPoints.getImage(entity.albums?.file ?? ""),
          senderId: '${entity.userId}',
          messageType: '${entity.type}',
        ),
      );
    }
  }

  void _onLongPress() {
    di<ToggleAppBarBloc>().add(const ToggleAppBarEvent(isToggle: true));
    di<ToggleAppBarBloc>().add(
      SelectedMessagesEvent(
        messageId: '${entity.id}',
        message: '${entity.message}',
        url: entity.albums?.file == ''
            ? ''
            : EndPoints.getImage(entity.albums?.file ?? ""),
        senderId: '${entity.userId}',
        messageType: '${entity.type}',
      ),
    );
  }

  void _onLongPressEnd(LongPressEndDetails _, BuildContext context) {
    ReactionAskany.showReactionBox(
      context,
      doubleTapLabel: "",
      offset: _.globalPosition,
      boxParamenters: ReactionBoxParamenters(
        brightness: Brightness.dark,
        iconSize: 30.h,
        iconSpacing: 5.w,
        radiusBox: 50.r,
        quantityPerPage: 6,
      ),
      emotionPicked: ReactController.instance.emotionPicked(entity),
      handlePressed: (Emotions emotion) =>
          ReactController.instance.handlePressed(entity, emotion),
    );
  }
}
