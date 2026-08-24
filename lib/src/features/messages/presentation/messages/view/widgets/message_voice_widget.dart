part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _MessageVoiceWidget extends StatelessWidget {
  const _MessageVoiceWidget({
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
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: !isMe && isLastMessage
                    ? 10.radius.copyWith(bottomLeft: 0.radiusCircular)
                    : isMe && isLastMessage
                        ? 10.radius.copyWith(bottomRight: 0.radiusCircular)
                        : 10.radius,
                color: isMe ? ColorManager.primary : ColorManager.white,
              ),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.end,
                children: [
                  if (entity.replay != null)
                    _ReplayWidget(
                      entity: entity,
                      isMe: isMe,
                      params: params,
                    ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: entity.replay == null
                          ? 4.radius
                          : BorderRadius.only(
                              bottomLeft: 6.radiusCircular,
                              bottomRight: 6.radiusCircular,
                            ),
                      // color: isMe
                      //     ? ColorManager.secondaryColor.withOpacity(0.6)
                      //     : const Color(0xFFCC6600),
                    ),
                    child: _VoiceBody(
                      url: entity.albums?.isLocal == true
                          ? entity.albums?.file ?? ""
                          : EndPoints.getImage(entity.albums?.file),
                      createAt: entity.createdAt,
                      isMe: isMe,
                      isLocal: (entity.albums?.isLocal ?? false),
                    ),
                  ),
                  //3.hBox,
                  _SeenWidget(entity: entity),
                  3.hBox,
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
    );
  }
}

class _VoiceBody extends StatefulWidget {
  const _VoiceBody({
    required this.url,
    required this.isMe,
    this.isLocal = false,
    this.createAt,
  });
  final String url;
  final String? createAt;
  final bool isLocal, isMe;

  @override
  State<_VoiceBody> createState() => _VoiceBodyState();
}

class _VoiceBodyState extends State<_VoiceBody> {
  late final VoiceController _controller;

  @override
  void initState() {
    _controller = VoicePlayerManager().voiceCtrl(widget.url, widget.isLocal);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant _VoiceBody oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      _controller.dispose();
      _controller = VoicePlayerManager().voiceCtrl(widget.url, widget.isLocal);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.none,
      alignment: widget.isMe
          ? AlignmentDirectional.topStart
          : AlignmentDirectional.topEnd,
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: 10.radiusCircular,
          topRight: 10.radiusCircular,
        ),
        child: VoiceMessageView(
          notActiveSliderColor:
              widget.isMe ? ColorManager.transparent : ColorManager.transparent,
          backgroundColor: widget.isMe
              ? ColorManager.primary
              : const Color.fromARGB(255, 29, 117, 4),
          circlesColor: ColorManager.white,
          activeSliderColor: ColorManager.white,
          counterTextStyle: context.bodySmall.copyWith(
            color: ColorManager.white,
          ),
          circlesTextStyle: context.bodySmall.copyWith(
            color: ColorManager.black,
          ),
          playPauseButtonLoadingColor: ColorManager.black,
          playIcon: const Icon(
            Icons.play_arrow_rounded,
            color: ColorManager.black,
          ),
          pauseIcon: const Icon(
            Icons.pause_rounded,
            color: ColorManager.black,
          ),
          refreshIcon: const Icon(
            Icons.refresh,
            color: ColorManager.black,
          ),
          controller: _controller,
          innerPadding: 2.h,
          cornerRadius: 0.r,
        ),
      ),
    );
  }
}

class VoicePlayerManager {
  static final VoicePlayerManager _instance = VoicePlayerManager._internal();

  factory VoicePlayerManager() => _instance;

  VoicePlayerManager._internal();

  final Map<String, VoiceController> _controllers = {};
  String? _currentPlayingUrl;

  VoiceController voiceCtrl(String url, bool isFile) {
    if (_controllers.containsKey(url)) {
      return _controllers[url]!;
    }

    final controller = VoiceController(
      audioSrc: url,
      isFile: isFile,
      maxDuration: const Duration(seconds: 60),
      onComplete: () {
        _currentPlayingUrl = null;
      },
      onPause: () {},
      onPlaying: () async {
        for (var entry in _controllers.entries) {
          if (entry.key != url && entry.value.isPlaying) {
            await entry.value.stopPlaying();
          }
        }
        _currentPlayingUrl = url;
      },
    );

    _controllers[url] = controller;
    controller.init();

    return controller;
  }

  Future<void> stopAll() async {
    for (var controller in _controllers.values) {
      if (controller.isPlaying) {
        await controller.stopPlaying();
      }
    }
    _currentPlayingUrl = null;
  }

  Future<void> disposeCtrl(String url) async {
    if (_controllers.containsKey(url)) {
      final controller = _controllers[url];
      if (controller != null) {
        if (controller.isInit || controller.isPlaying) {
          await controller.stopPlaying();
        }
        await controller.dispose();
      }
      _controllers.remove(url);
    }
  }

  Future<void> disposeAll() async {
    for (var controller in _controllers.values) {
      await controller.stopPlaying();
      await controller.dispose();
    }
    _controllers.clear();
    _currentPlayingUrl = null;
  }
}
