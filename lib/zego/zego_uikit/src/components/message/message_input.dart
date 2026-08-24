// Flutter imports:
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/room_header/room_information/user_row_widget.dart';
import 'package:general/src/features/room/presentation/yallow_banner/controller/controller.dart';
import 'package:general/src/features/room/room.dart';

class ZegoInRoomMessageInput extends StatefulWidget {
  const ZegoInRoomMessageInput({
    super.key,
    this.placeHolder = 'Say something...',
    this.payloadAttributes,
    this.backgroundColor,
    this.inputBackgroundColor,
    this.textColor,
    this.textHintColor,
    this.cursorColor,
    this.buttonColor,
    this.borderRadius,
    this.enabled = true,
    this.autofocus = true,
    this.onSubmit,
    this.valueNotifier,
    this.focusNotifier,
    this.mention,
  });

  final String placeHolder;
  final String? mention;
  final Map<String, String>? payloadAttributes;
  final Color? backgroundColor;
  final Color? inputBackgroundColor;
  final Color? textColor;
  final Color? textHintColor;
  final Color? cursorColor;
  final Color? buttonColor;
  final double? borderRadius;
  final bool enabled;
  final bool autofocus;
  final VoidCallback? onSubmit;
  final ValueNotifier<String>? valueNotifier;
  final ValueNotifier<bool>? focusNotifier;

  @override
  State<ZegoInRoomMessageInput> createState() => _ZegoInRoomMessageInputState();
}

class _ZegoInRoomMessageInputState extends State<ZegoInRoomMessageInput> {
  final TextEditingController textController = TextEditingController();
  final ValueNotifier<bool> isEmptyNotifier = ValueNotifier(true);
  final FocusNode focusNode = FocusNode();
  static final ValueNotifier<String> yallowBannerPrice =
      ValueNotifier<String>("0");
  final ValueNotifier<int> charCount = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    getUserCoins();
    focusNode.addListener(onFocusChange);

    if (widget.mention != null) {
      textController.text = widget.mention!;
    }

    if (widget.valueNotifier != null) {
      textController.text = widget.valueNotifier!.value;
      isEmptyNotifier.value = textController.text.isEmpty;
    }
  }

  @override
  void dispose() {
    YallowBannerController().isYallowBannerEnabled.value = false;
    focusNode
      ..removeListener(onFocusChange)
      ..dispose();
    textController.dispose();
    super.dispose();
  }

  void onFocusChange() {
    widget.focusNotifier?.value = focusNode.hasFocus;
  }

  void _showMentionDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.h)),
      ),
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.3,
          minChildSize: 0.2,
          maxChildSize: 0.5,
          builder: (context, scrollController) {
            return StreamBuilder<List<ZegoUIKitUser>>(
              stream: ZegoUIKit.instance
                  .getUserListStream()
                  .distinct((prev, next) => equalsUserLists(prev, next)),
              initialData: ZegoUIKit.instance.getAllUsers(),
              builder: (context, snapshot) {
                final allUsers = snapshot.data ?? const [];
                final mentionedNames = RegExp(r'@([\w_]+)')
                    .allMatches(textController.text)
                    .map((m) => m.group(1)?.toLowerCase())
                    .whereType<String>()
                    .toSet();

                // 🔹 Remove current user and already mentioned ones
                final users = List.of(allUsers)
                  ..removeWhere((element) =>
                      element.name == MyDataModel.getInstance().name ||
                      mentionedNames.contains(
                        element.name.replaceAll(' ', '_').toLowerCase(),
                      ));

                if (users.isEmpty) {
                  return const SizedBox();
                }
                return ListView.separated(
                  controller: scrollController,
                  itemCount: users.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (context, _) => Container(
                    color: ColorManager.grey.withValues(alpha: 0.1),
                    height: 1.h,
                    width: ScreenUtil().screenWidth,
                  ),
                  itemBuilder: (context, index) {
                    final userId = int.parse(users[index].id);
                    final cachedUser = UsersCache().getUser(userId);
                    if (cachedUser != null) {
                      return GestureDetector(
                        onTap: () {
                          final text = textController.text;
                          final newText = text.replaceRange(
                            text.lastIndexOf('@'),
                            text.length,
                            "@${(cachedUser.name ?? '').replaceAll(' ', '_')} ",
                          );
                          textController.text = newText;
                          textController.selection = TextSelection.fromPosition(
                            TextPosition(offset: textController.text.length),
                          );

                          // update char count after inserting mention
                          charCount.value = textController.text.length;

                          Navigator.pop(context); // close bottom sheet
                        },
                        child: UserRowWidget(
                          isAdmin: false,
                          canClick: false,
                          ownerId: RoomData.instance.room.id.toString(),
                          frame: cachedUser.frame ?? "",
                          vip: cachedUser.vipImage ?? "",
                          image: cachedUser.image ?? "",
                          name: cachedUser.name ?? "",
                          id: users[index].id,
                          gender: cachedUser.gender ?? 1,
                          senderImage: cachedUser.senderLevelImage ?? "",
                          receiverImage: cachedUser.receiverLevelImage ?? "",
                          age: cachedUser.age ?? 0,
                          uuid: cachedUser.uuid ?? "",
                          coloredName:
                              (cachedUser.vipColorName?.isNotEmpty == true)
                                  ? Color(int.parse(cachedUser.vipColorName!
                                      .replaceFirst('#', '0xff')))
                                  : ColorManager.black,
                          imageColorEntity: cachedUser.imageColorEntity,
                          specialId: cachedUser.specialId,
                          idImage: cachedUser.idImage ?? '',
                        ),
                      );
                    } else {
                      return FutureBuilder<Map<int, UserInRoomModel>>(
                        future: getUsersByIds([userId]),
                        builder: (context, snapshot) {
                          final fetchedUser =
                              snapshot.data?[userId] ?? const UserInRoomModel();

                          return GestureDetector(
                            onTap: () {
                              final text = textController.text;
                              final newText = text.replaceRange(
                                text.lastIndexOf('@'),
                                text.length,
                                "@${(fetchedUser.name ?? '').replaceAll(' ', '_')} ",
                              );
                              textController.text = newText;
                              textController.selection =
                                  TextSelection.fromPosition(
                                TextPosition(
                                    offset: textController.text.length),
                              );

                              // update char count after inserting mention
                              charCount.value = textController.text.length;

                              Navigator.pop(context); // close bottom sheet
                            },
                            child: UserRowWidget(
                              isAdmin: false,
                              canClick: false,
                              ownerId: RoomData.instance.room.id.toString(),
                              frame: fetchedUser.frame ?? "",
                              vip: fetchedUser.vipImage ?? "",
                              image: fetchedUser.image ?? "",
                              name: fetchedUser.name ?? "",
                              id: users[index].id,
                              gender: fetchedUser.gender ?? 1,
                              senderImage: fetchedUser.senderLevelImage ?? "",
                              receiverImage:
                                  fetchedUser.receiverLevelImage ?? "",
                              age: fetchedUser.age ?? 0,
                              uuid: fetchedUser.uuid ?? "",
                              coloredName:
                                  (fetchedUser.vipColorName?.isNotEmpty == true)
                                      ? Color(int.parse(fetchedUser
                                          .vipColorName!
                                          .replaceFirst('#', '0xff')))
                                      : ColorManager.black,
                              imageColorEntity: fetchedUser.imageColorEntity,
                              specialId: fetchedUser.specialId,
                              idImage: fetchedUser.idImage ?? '',
                            ),
                          );
                        },
                      );
                    }
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: YallowBannerController().isYallowBannerEnabled,
      builder: (context, bool value, Widget? child) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 15.zR, vertical: 15.zR),
          color: widget.backgroundColor ??
              const Color(0xff222222).withValues(alpha: 0.8),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 90.zR),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () /* async */ {
                    /* await */ getUserPopUp();
                    if (!mounted) return;

                    final myCoins =
                        int.tryParse(RoomData.instance.myCoins.value) ?? 0;
                    final price = int.tryParse(yallowBannerPrice.value) ?? 0;

                    if (myCoins >= price) {
                      YallowBannerController().isYallowBannerEnabled.value =
                          !YallowBannerController().isYallowBannerEnabled.value;
                    } else {
                      Methods.showToast(
                        context,
                        isError: true,
                        message: StringManager.goRecharge.tr(),
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      vertical: 5.h,
                      horizontal: 10.w,
                    ),
                    decoration: BoxDecoration(
                      color: value
                          ? ColorManager.yellow
                          : ColorManager.grey.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(StringManager.specialBar.tr()),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width: 10.zR),
                    ValueListenableBuilder<String>(
                      valueListenable: yallowBannerPrice,
                      builder: (context, String value, Widget? child) =>
                          messageInput(numPobUp: value),
                    ),
                    SizedBox(width: 10.zR),
                    sendButton(),
                    SizedBox(width: 10.zR),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget messageInput({required String numPobUp}) {
    final messageSendCursorColor =
        widget.cursorColor ?? const Color(0xffA653ff);
    final messageSendHintStyle = TextStyle(
      color: widget.textHintColor ?? const Color(0xffa4a4a4),
      fontSize: 28.zR,
      fontWeight: FontWeight.w400,
    );
    final messageSendInputStyle = TextStyle(
      color: widget.textColor ?? Colors.white,
      fontSize: 28.zR,
      fontWeight: FontWeight.w400,
    );

    return ValueListenableBuilder<int>(
      valueListenable: charCount,
      builder: (context, count, _) {
        return Expanded(
          child: Container(
            constraints: BoxConstraints(
              minHeight: 78.zR,
              maxHeight: 180.zR,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.zR),
            ),
            child: TextField(
              enabled: widget.enabled,
              keyboardType: TextInputType.multiline,
              minLines: 1,
              maxLines: 3,
              autofocus: widget.autofocus,
              focusNode: focusNode,
              inputFormatters: [
                LengthLimitingTextInputFormatter(100),
              ],
              controller: textController,
              onChanged: (String inputMessage) {
                if (inputMessage.endsWith('@')) {
                  _showMentionDialog();
                }
                widget.valueNotifier?.value = inputMessage;

                final valueIsEmpty = inputMessage.isEmpty;
                if (valueIsEmpty != isEmptyNotifier.value) {
                  isEmptyNotifier.value = valueIsEmpty;
                }

                charCount.value = inputMessage.length;
              },
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => send(),
              cursorColor: messageSendCursorColor,
              cursorHeight: 30.zR,
              cursorWidth: 3.zR,
              style: messageSendInputStyle,
              decoration: InputDecoration(
                hintText: YallowBannerController().isYallowBannerEnabled.value
                    ? '${StringManager.youWillSpend.tr()}:$numPobUp'
                    : widget.placeHolder,
                hintStyle: messageSendHintStyle,
                contentPadding: EdgeInsets.only(
                  left: 20.zR,
                  top: -5.zR,
                  right: 20.zR,
                  bottom: 15.zR,
                ),
                border: InputBorder.none,
                counterText: '$count / 100',
              ),
            ),
          ),
        );
      },
    );
  }

  Widget sendButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: isEmptyNotifier,
      builder: (context, bool isEmpty, Widget? child) {
        return ZegoTextIconButton(
          onPressed: () {
            if (!isEmpty) send();
          },
          icon: ButtonIcon(
            icon: const Icon(Icons.send, color: Colors.white),
            backgroundColor: widget.buttonColor,
          ),
          iconSize: Size(68.zR, 68.zR),
          buttonSize: Size(72.zR, 72.zR),
        );
      },
    );
  }

  void send() {
    if (textController.text.isEmpty) {
      ZegoLoggerService.logInfo(
        'message is empty',
        tag: 'uikit-component',
        subTag: 'in room message input',
      );
      return;
    }

    if (YallowBannerController().isYallowBannerEnabled.value) {
      di<OnRoomBloc>().add(
        SendYallowBannerEvent(
          roomId: RoomData.instance.room.id.toString(),
          message: textController.text.trim(),
        ),
      );
    }

    ZegoUIKit().sendInRoomMessage(
      ZegoInRoomMessage.jsonBody(
        message: textController.text.trim(),
        attributes: {
          "img": MyDataModel.getInstance().profile?.image ?? "",
          "bu": MyDataModel.getInstance().bubble ?? "",
          "buId": MyDataModel.getInstance().bubbleId.toString(),
          "sL": MyDataModel.getInstance().level?.senderImage ?? "",
          "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
          "v": MyDataModel.getInstance().vip1?.img1 ?? "",
          "c": MyDataModel.getInstance().vip1?.colorName ?? "",
          'type': 'message',
        },
      ),
    );

    textController.clear();
    widget.valueNotifier?.value = '';
    widget.onSubmit?.call();
  }

  Future<void> getUserPopUp() async {
    final result = await RoomRemoteDataSourceImp(di()).fetchConfigKey(
      const GetConfigKeyPram(specialBar: "special_bar_coin"),
    );
    yallowBannerPrice.value = result.data?.specialBar ?? '0';
  }
}
