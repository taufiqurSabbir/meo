import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/cupertino.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/on_multiable_tab.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/cp/presentation/cp_store/bloc/cp_relations/cp_relations_bloc.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/messages/presentation/messages/blocs/make_react/react_controller.dart';
import 'package:general/src/features/messages/presentation/messages/view/components/messages/deleted_message_body.dart';
import 'package:general/src/features/messages/presentation/messages/view/widgets/pagination_loading_widget.dart';
import 'package:general/src/features/messages/presentation/messages/view/widgets/show_delete_dialog.dart';
import 'package:general/src/features/room/room.dart';
import 'package:reaction_askany/models/emotions.dart';
import 'package:reaction_askany/models/reaction_box_paramenters.dart';
import 'package:reaction_askany/reaction_askany.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voice_message_package/voice_message_package.dart';

import '../../../../../../zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';
import '../blocs/text_field_bloc/text_field__bloc.dart';

part 'components/app_bar/normal_app_bar_body.dart';

part 'components/app_bar/selected_app_bar_body.dart';

part 'components/messages/attach_dialog_body.dart';

part 'components/messages/card_message_body.dart';

part 'widgets/cp_message.dart';

part 'widgets/emojis_widget.dart';

part 'widgets/message_image_and_text_widget.dart';

part 'widgets/message_image_widget.dart';

part 'widgets/message_text_widget.dart';

part 'widgets/message_video_widget.dart';

part 'widgets/message_voice_widget.dart';

part 'widgets/replay_widget.dart';

part 'widgets/seen_widget.dart';

part 'widgets/select_media_widget.dart';

class MessagesPage extends StatefulWidget {
  final MessagesParameter params;

  const MessagesPage({super.key, required this.params});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final FetchMessagesBloc _messagesBloc = di<FetchMessagesBloc>();

  @override
  void initState() {
    // if (di<ToggleAppBarBloc>().state.isShowRoomCard != true) {
    //   di<ToggleAppBarBloc>().add(const ShowRoomCardEvent(isShowRoomCard: true));
    // }
    _messagesBloc.add(
      FetchMessagesEvent(
        params: FetchMessagesParamsUC(
          userId: widget.params.userId,
        ),
        isFirstPage: true,
      ),
    );
    _messagesBloc.add(
      AddListenerEvent(
        params: FetchMessagesParamsUC(
          userId: widget.params.userId,
          // page: '${_messagesBloc.state.currentPage}',
        ),
      ),
    );
    super.initState();
  }

  @override
  void dispose() {
    di<ToggleAppBarBloc>().add(const InitAppBarEvent());
    _messagesBloc
        // ..add(const CloseMessagesEvent())
        .add(
      RemoveListenerEvent(
        params: FetchMessagesParamsUC(userId: widget.params.userId),
      ),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) async {
        if (di<ToggleAppBarBloc>().state.isToggle == true) {
          di<ToggleAppBarBloc>().add(const ToggleAppBarEvent(isToggle: false));
          return;
        }
      },
      child: BlocBuilder<ToggleAppBarBloc, ToggleAppBarState>(
        bloc: di<ToggleAppBarBloc>(),
        builder: (context, __) {
          return Scaffold(
            appBar: AppBarWidget(
              backgroundColor: ColorManager.white,
              isShowBack: false,
              height: 70.h,
              title: __.isToggle == true
                  ? _SelectedAppBarBody(bloc: di<ToggleAppBarBloc>())
                  : _NormalAppBarBody(params: widget.params),
            ),
            backgroundColor: ColorManager.offWhite,
            body: Stack(
              alignment: AlignmentDirectional.bottomEnd,
              children: [
                Column(
                  children: [
                    BlocBuilder<FetchMessagesBloc, FetchMessagesState>(
                        bloc: _messagesBloc,
                        builder: (context, state) {
                          return Directionality(
                            textDirection: TextDirection.ltr,
                            child: Expanded(
                              child: HandlingDataWidget(
                                needLoadingWidget: true,
                                reqState: state.reqState,
                                title: StringManager.noMessages.tr(),
                                subTitle: StringManager.noMessagesMsg.tr(),
                                onTap: () {
                                  _messagesBloc.add(
                                    FetchMessagesEvent(
                                      params: FetchMessagesParamsUC(
                                        userId: widget.params.userId,
                                      ),
                                      isLoading: false,
                                    ),
                                  );
                                },
                                child: Skeletonizer(
                                  enabled:
                                      state.reqState == RequestState.loading,
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    reverse: true,
                                    padding: context.paddingOnly(bottom: 20),
                                    separatorBuilder: (context, index) =>
                                        20.hBox,
                                    controller: state.scrollController,
                                    itemBuilder: (context, index) {
                                      if (state.reqState ==
                                          RequestState.loading) {
                                        return Container(
                                          margin: context.paddingSymmetric(
                                              vertical: 10),
                                          child: Row(
                                            mainAxisAlignment: index % 2 == 0
                                                ? MainAxisAlignment.end
                                                : MainAxisAlignment.start,
                                            children: [
                                              if (index % 2 != 0)
                                                Container(
                                                  width: 40.w,
                                                  height: 40.h,
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[300],
                                                    shape: BoxShape.circle,
                                                  ),
                                                  margin: context.paddingOnly(
                                                      end: 8),
                                                ),
                                              Container(
                                                width: 200.w,
                                                padding: context.paddingAll(5),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[300],
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: const Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text("user name"),
                                                    Text("message from user"),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      } else {
                                        final currentMessage =
                                            state.data[index];
                                        bool isMe = Methods.isMe(
                                            currentMessage.userId.toString());
                                        final isLastMessage = (index == 0) ||
                                            (state.data[index - 1].userId !=
                                                currentMessage.userId);
                                        return (currentMessage
                                                            .receiverDeleted ==
                                                        true &&
                                                    currentMessage
                                                            .senderDeleted ==
                                                        true) ||
                                                (currentMessage.senderDeleted ==
                                                        true &&
                                                    isMe)
                                            ? TheDeletedMessage(
                                                createdAt:
                                                    '${currentMessage.createdAt}',
                                                userId:
                                                    '${currentMessage.userId}',
                                                image: widget.params.image,
                                                isLastMessage: isLastMessage,
                                              )
                                            : _CardMessageBody(
                                                entity: currentMessage,
                                                params: widget.params,
                                                isLastMessage: isLastMessage,
                                              );
                                      }
                                    },
                                    itemCount:
                                        state.reqState == RequestState.loading
                                            ? 5
                                            : state.data.length,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                    15.hBox,
                    BlocBuilder<TextFieldBloc, TextFieldStates>(
                      bloc: di<TextFieldBloc>(),
                      builder: (context, state) {
                        return _SendMessageFieldBody(
                          parameter: widget.params,
                          toggleState: __,
                        );
                      },
                    ),
                  ],
                ),
                if (di<ToggleAppBarBloc>().state.isShowMore) ...[
                  Positioned.fill(
                    child: Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerDown: (_) {
                        if (di<ToggleAppBarBloc>().state.isShowMore) {
                          di<ToggleAppBarBloc>()
                              .add(const ShowAttachBoxEvent(isShowMore: false));
                        }
                      },
                      child: const SizedBox(),
                    ),
                  ),
                  _AttachDialogBody(params: widget.params),
                ],
                if (widget.params.inRoom == true)
                  BlocBuilder<FetchMessagesBloc, FetchMessagesState>(
                    bloc: _messagesBloc,
                    builder: (context, state) {
                      return (state.room?.roomOwnerId != null &&
                              state.room!.roomOwnerId != 0 &&
                              state.room?.room?.id != 0)
                          ? Align(
                              alignment: AlignmentDirectional.topCenter,
                              child: SizedBox(
                                child: Stack(
                                  children: [
                                    Container(
                                      margin: context.paddingSymmetric(
                                          horizontal: 15),
                                      padding: context.paddingAll(3),
                                      decoration: BoxDecoration(
                                        color: ColorManager.lightGreen,
                                        borderRadius: 10.radius,
                                      ),
                                      child: Row(
                                        children: [
                                          Stack(
                                            alignment: AlignmentDirectional
                                                .bottomCenter,
                                            children: [
                                              UserImage(
                                                image: widget.params.image,
                                                imageSize: 50,
                                                borderRadius: 10.radius,
                                              ),
                                              ShowSVGA(
                                                svgaAssetPath: AssetsManager
                                                    .visitorCounterWhite,
                                                height: 20.h,
                                                width: 40.h,
                                              ),
                                            ],
                                          ),
                                          10.wBox,
                                          TextWidget(
                                            StringManager.havingFun.tr(),
                                            style: context.bodyMedium.colorExt(
                                                ColorManager.blackColor),
                                          ),
                                          const Spacer(),
                                          MultiTapCard(
                                            onTap: () {
                                              if (RoomData.instance.inRoom ==
                                                      true &&
                                                  LayoutPage
                                                          .isKeepInRoom.value ==
                                                      false) {
                                                if (RoomData.instance.room.id ==
                                                    state.room?.room?.id) {
                                                  context.popUntilRoute(
                                                      Routes.roomScreen);
                                                  return;
                                                }
                                                ZegoLiveAudioRoomManagers()
                                                    .uninitPluginAndManagers();
                                                ZegoUIKitPrebuiltLiveAudioRoomController()
                                                    .private
                                                    .uninitByPrebuilt();
                                                ZegoUIKitPrebuiltLiveAudioRoomController()
                                                    .seat
                                                    .private
                                                    .uninitByPrebuilt();
                                                ZegoUIKitPrebuiltLiveAudioRoomController()
                                                    .room
                                                    .private
                                                    .uninitByPrebuilt();
                                                ZegoUIKitPrebuiltLiveAudioRoomController()
                                                    .user
                                                    .private
                                                    .uninitByPrebuilt();
                                                ZegoUIKitPrebuiltLiveAudioRoomController()
                                                    .audioVideo
                                                    .private
                                                    .uninitByPrebuilt();
                                                Methods().exitFromRoom(
                                                  RoomData.instance.room.ownerId
                                                      .toString(),
                                                  RoomData.instance.room.id!,
                                                  context,
                                                );
                                                context.popUntilRoute(
                                                    Routes.layout);
                                                Future.delayed(
                                                  const Duration(
                                                    milliseconds: 500,
                                                  ),
                                                );
                                              }
                                              Methods().checkIfRoomHasPassword(
                                                context: navKey
                                                    .currentState!.context,
                                                roomData: RoomEntity(
                                                  passwordStatus:
                                                      state.room?.hasPassword ??
                                                          false,
                                                  ownerId:
                                                      state.room?.roomOwnerId ??
                                                          0,
                                                  id: state.room?.room?.id ?? 0,
                                                  name:
                                                      state.room?.room?.name ??
                                                          "",
                                                  cover:
                                                      state.room?.room?.image ??
                                                          "",
                                                  roomBackground: state
                                                          .room
                                                          ?.room
                                                          ?.roomBackground ??
                                                      "",
                                                  mode: state.room?.room?.mode
                                                          .toString() ??
                                                      '',
                                                  uuidOwnerRoom:
                                                      state.room?.owner?.uuid ??
                                                          "",
                                                  giftPrice:
                                                      state.room?.room?.exp ??
                                                          "",
                                                ),
                                              );
                                            },
                                            child: Container(
                                              width: 70.w,
                                              height: 28.h,
                                              padding: context.paddingSymmetric(
                                                  horizontal: 10, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: ColorManager.orange,
                                                borderRadius: 20.radius,
                                              ),
                                              child: Center(
                                                child: TextWidget(
                                                  StringManager.go.tr(),
                                                  style: context.bodyMedium.bold
                                                      .colorExt(ColorManager
                                                          .whiteColor),
                                                ),
                                              ),
                                            ),
                                          ),
                                          10.wBox,
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      right: 10,
                                      child: Container(
                                        padding: context.paddingAll(2),
                                        decoration: BoxDecoration(
                                          color: ColorManager.black
                                              .withValues(alpha: (0.15)),
                                          shape: BoxShape.circle,
                                        ),
                                        child: GestureDetector(
                                          onTap: () {
                                            di<ToggleAppBarBloc>().add(
                                              const ShowRoomCardEvent(
                                                isShowRoomCard: false,
                                              ),
                                            );
                                          },
                                          child: Icon(
                                            Icons.close,
                                            color: ColorManager.white,
                                            size: 13.h,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox();
                    },
                  ),
                Positioned(
                  top: 0,
                  child: BlocBuilder<FetchMessagesBloc, FetchMessagesState>(
                    bloc: _messagesBloc,
                    builder: (context, state) {
                      return PaginationLoader(
                          isVisible: state.isPagination == true);
                    },
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SendMessageFieldBody extends StatefulWidget {
  const _SendMessageFieldBody({
    required this.parameter,
    required this.toggleState,
  });

  final MessagesParameter parameter;
  final ToggleAppBarState toggleState;

  @override
  State<_SendMessageFieldBody> createState() => _SendMessageFieldBodyState();
}

class _SendMessageFieldBodyState extends State<_SendMessageFieldBody> {
  late final TextEditingController messageController;
  final ValueNotifier<bool> isEnglishNotifier = ValueNotifier<bool>(true);
  bool isEnglish = true;
  int messageNum = 0;

  @override
  void initState() {
    messageController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  bool isFirstCharEnglish(String text) {
    if (text.isEmpty) return false;
    final firstChar = text[0];
    final englishRegExp = RegExp(r'[a-zA-Z]');
    return englishRegExp.hasMatch(firstChar);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: ColorManager.transparent,
      color: ColorManager.offWhite,
      margin: context.paddingZero(),
      child: Padding(
        padding: context.paddingOnly(top: 10, bottom: 5, end: 7, start: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ReplayBoxBody(
                state: widget.toggleState, name: widget.parameter.name),
            BlocConsumer<SendMessagesBloc, SendMessagesState>(
              listener: (context, state) {
                if (state.reqState.isLoading) {
                  di<ToggleAppBarBloc>().add(const InitAppBarEvent());
                }
              },
              bloc: di<SendMessagesBloc>(),
              builder: (context, state) {
                return ValueListenableBuilder<bool>(
                  valueListenable: isEnglishNotifier,
                  builder: (context, isEnglish, child) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // if (di<TextFieldBloc>().state.isRecording == false)
                        //   Padding(
                        //     padding: context.paddingOnly(
                        //         start: 5, bottom: 0.0, end: 5),
                        //     child: IconButton(
                        //       onPressed: () async => pickImage(camera: false),
                        //       icon: Image.asset(
                        //         AssetsManager.galleryAdd,
                        //         height: 25.h,
                        //         width: 25.w,
                        //       ),
                        //     ),
                        //   ),
                        Expanded(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: isEnglishNotifier,
                            builder: (context, isEnglish, child) {
                              return di<TextFieldBloc>().state.isRecording ==
                                      false
                                  ? TextInputWidget(
                                      StringManager.typeSomething.tr(),
                                      isTappedOutside: false,
                                      onChanged: (value) {
                                        if (value != null && value.isNotEmpty) {
                                          if (isFirstCharEnglish(value[0]) &&
                                              value.length == 1) {
                                            isEnglishNotifier.value = true;
                                          } else if (!isFirstCharEnglish(
                                              value[0])) {
                                            isEnglishNotifier.value = false;
                                          }
                                        }
                                      },
                                      controller: messageController,
                                      hintStyle: context.bodyMedium.colorExt(
                                          ColorManager.lightBlackChat),
                                      textColor: ColorManager.black,
                                      cursorColor: ColorManager.black,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: 30.radius,
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: context.paddingSymmetric(
                                          horizontal: 15, vertical: 5),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: 30.radius,
                                        borderSide: BorderSide.none,
                                      ),
                                      fillColor: ColorManager.white,
                                      suffixIcon: Icons.attach_file,
                                      suffixColor: ColorManager.grey,
                                      onPressed: () {
                                        if (di<ToggleAppBarBloc>()
                                                .state
                                                .isShowMore ==
                                            true) {
                                          di<ToggleAppBarBloc>().add(
                                              const ShowAttachBoxEvent(
                                                  isShowMore: false));
                                        } else {
                                          di<ToggleAppBarBloc>().add(
                                              const ShowAttachBoxEvent(
                                                  isShowMore: true));
                                        }
                                      },
                                    )
                                  : Container(
                                      margin: context.paddingOnly(bottom: 7.0),
                                      child: Stack(
                                        alignment:
                                            AlignmentDirectional.centerEnd,
                                        children: [
                                          _VoiceBoxBody(
                                            onTap: () => _voice(),
                                          ),
                                          GestureDetector(
                                            onTap: () async {
                                              if (widget
                                                      .parameter.isNotFriend ==
                                                  true) {
                                                int messageNum = 0;
                                                for (var v
                                                    in di<FetchMessagesBloc>()
                                                        .state
                                                        .data) {
                                                  if (v.userId.toString() ==
                                                      MyDataModel.getInstance()
                                                          .id
                                                          .toString()) {
                                                    messageNum++;
                                                  }
                                                }
                                                if (di<FetchMessagesBloc>()
                                                        .state
                                                        .data
                                                        .length >=
                                                    6) {
                                                  Methods.showToast(context,
                                                      isError: true,
                                                      message: StringManager
                                                          .youHaveReachedLimitMessages
                                                          .tr());
                                                } else if (messageNum >= 3) {
                                                  Methods.showToast(context,
                                                      isError: true,
                                                      message: StringManager
                                                          .youHaveReachedLimitMessages
                                                          .tr());
                                                } else {
                                                  if (di<TextFieldBloc>()
                                                          .state
                                                          .isRecording ==
                                                      false) {
                                                    if (await Methods
                                                        .isCheckInternet()) {
                                                      _message(
                                                          messageController);
                                                      messageController.clear();
                                                    } else {
                                                      Methods.showToast(context,
                                                          isError: true,
                                                          message: StringManager
                                                              .internetConnection
                                                              .tr());
                                                    }
                                                  } else {
                                                    di<TextFieldBloc>()
                                                        .toggleRecorder();
                                                    _voice();
                                                  }
                                                }
                                              } else {
                                                if (di<TextFieldBloc>()
                                                        .state
                                                        .isRecording ==
                                                    false) {
                                                  if (messageController
                                                          .text.length >
                                                      255) {
                                                    Methods.showToast(context,
                                                        isError: true,
                                                        message: StringManager
                                                            .youHaveReachedLimitMessages
                                                            .tr());
                                                  } else {
                                                    if (await Methods
                                                        .isCheckInternet()) {
                                                      _message(
                                                          messageController);
                                                      messageController.clear();
                                                    } else {
                                                      Methods.showToast(context,
                                                          isError: true,
                                                          message: StringManager
                                                              .internetConnection
                                                              .tr());
                                                    }
                                                  }
                                                } else {
                                                  di<TextFieldBloc>()
                                                      .toggleRecorder();
                                                  _voice();
                                                }
                                              }
                                            },
                                            child: Container(
                                              padding: context.paddingAll(10),
                                              margin:
                                                  context.paddingOnly(end: 5),
                                              decoration: BoxDecoration(
                                                  color: ColorManager.primary,
                                                  shape: BoxShape.circle),
                                              child: Image.asset(
                                                AssetsManager.send,
                                                height: 20.h,
                                                color: ColorManager.white,
                                                width: 20.w,
                                                scale: 2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                            },
                          ),
                        ),
                        if (di<TextFieldBloc>().state.isRecording == false) ...[
                          5.wBox,
                          SizedBox(
                            width: 73.w,
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    di<TextFieldBloc>().toggleRecorder();
                                  },
                                  child: Image.asset(
                                    AssetsManager.mic,
                                    height: 20.5.h,
                                    width: 20.5.w,
                                    //color: ColorManager.white,
                                  ),
                                ),
                                5.wBox,
                                Container(
                                  margin: context.paddingAll(2),
                                  child: BlocBuilder<FetchMessagesBloc,
                                          FetchMessagesState>(
                                      bloc: di<FetchMessagesBloc>(),
                                      builder: (context, state) {
                                        messageNum = 0;
                                        for (var v in di<FetchMessagesBloc>()
                                            .state
                                            .data) {
                                          if (v.userId ==
                                              MyDataModel.getInstance().id) {
                                            messageNum++;
                                          }
                                        }
                                        return GestureDetector(
                                          onTap: () async {
                                            if (widget.parameter.isNotFriend ==
                                                true) {
                                              final messagesCount =
                                                  di<FetchMessagesBloc>()
                                                      .state
                                                      .data
                                                      .length;

                                              if (messagesCount >= 6) {
                                                Methods.showToast(context,
                                                    isError: true,
                                                    message: StringManager
                                                        .youHaveReachedLimitMessages
                                                        .tr());
                                              } else if (messageNum >= 3) {
                                                Methods.showToast(context,
                                                    isError: true,
                                                    message: StringManager
                                                        .youHaveReachedLimitMessages
                                                        .tr());
                                              } else {
                                                if (di<TextFieldBloc>()
                                                        .state
                                                        .isRecording ==
                                                    false) {
                                                  if (messageController
                                                          .text.length >
                                                      255) {
                                                    Methods.showToast(context,
                                                        isError: true,
                                                        message: StringManager
                                                            .youHaveReachedLimitMessages
                                                            .tr());
                                                  } else {
                                                    if (await Methods
                                                        .isCheckInternet()) {
                                                      _message(
                                                          messageController);
                                                      messageController.clear();
                                                    } else {
                                                      Methods.showToast(context,
                                                          isError: true,
                                                          message: StringManager
                                                              .internetConnection
                                                              .tr());
                                                    }
                                                  }
                                                } else {
                                                  di<TextFieldBloc>()
                                                      .toggleRecorder();
                                                  _voice();
                                                }
                                              }
                                            } else {
                                              if (di<TextFieldBloc>()
                                                      .state
                                                      .isRecording ==
                                                  false) {
                                                if (messageController
                                                        .text.length >
                                                    255) {
                                                  Methods.showToast(context,
                                                      isError: true,
                                                      message: StringManager
                                                          .youHaveReachedLimitMessages
                                                          .tr());
                                                } else {
                                                  if (await Methods
                                                      .isCheckInternet()) {
                                                    _message(messageController);
                                                    messageController.clear();
                                                  } else {
                                                    Methods.showToast(
                                                      context,
                                                      isError: true,
                                                      message: StringManager
                                                          .internetConnection
                                                          .tr(),
                                                    );
                                                  }
                                                }
                                              } else {
                                                Methods.printLog(
                                                    '🎙️ [20] Voice recording mode active — sending voice...');
                                                di<TextFieldBloc>()
                                                    .toggleRecorder();
                                                _voice();
                                                Methods.printLog(
                                                    '✅ [21] Voice message sent');
                                              }
                                            }
                                          },
                                          child: Container(
                                            padding: context.paddingAll(10),
                                            margin: context.paddingAll(2),
                                            decoration: BoxDecoration(
                                                color: ColorManager.primary,
                                                shape: BoxShape.circle),
                                            child: Transform.rotate(
                                              angle: Methods.getLang() == 'ar'
                                                  ? 4.57
                                                  : 0,
                                              child: Image.asset(
                                                AssetsManager.send,
                                                height: 18.h,
                                                width: 18.w,
                                                color: ColorManager.white,
                                                scale: 3,
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                ),
                              ],
                            ),
                          ),
                        ]

                        // di<TextFieldBloc>().state.isRecording == false
                        //     ? Row(
                        //         children: [
                        //           Padding(
                        //             padding: context.paddingOnly(
                        //                 start: 5, bottom: 0.0, end: 5),
                        //             child: IconButton.filled(
                        //               onPressed: () {
                        //                 di<TextFieldBloc>().toggleRecorder();
                        //               },
                        //               style: TextButton.styleFrom(
                        //                 padding: context.paddingZero(),
                        //                 minimumSize: Size(45.w, 45.h),
                        //                 backgroundColor:
                        //                     ColorManager.secondaryColor,
                        //                 shape: RoundedRectangleBorder(
                        //                   borderRadius: 30.radius,
                        //                   side: BorderSide.none,
                        //                 ),
                        //               ),
                        //               icon: Image.asset(
                        //                 AssetsManager.mic,
                        //                 height: 20.5.h,
                        //                 width: 20.5.w,
                        //                 color: ColorManager.white,
                        //               ),
                        //             ),
                        //           ),
                        //         ],
                        //       )
                        //     : 0.wBox,
                      ],
                    );
                  },
                );
              },
            ),
            10.hBox,
          ],
        ),
      ),
    );
  }

  Future<void> pickImage({bool camera = true}) async {
    if (!(await Methods.isCheckInternet())) {
      Methods.showToast(context,
          isError: true, message: StringManager.internetConnection.tr());
      return;
    }
    final ImagePicker picker = ImagePicker();
    final result = await picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
    );
    if (result == null) return;
    final String path = result.path;

    di<SendMessagesBloc>().add(
      SendMessagesEvent(
        userId: widget.parameter.userId,
        isNotFriend: widget.parameter.isNotFriend,
        xFile: File(path),
        type: 'image',
context:context ,
        messageId: di<ToggleAppBarBloc>().state.replay?.messageId,
      ),
    );
    String formattedTime = DateFormat('hh:mm:ss a').format(DateTime.now());
    int currentTime = DateTime.now().millisecondsSinceEpoch;

    final MessagesEntity messagesEntity = MessagesEntity(
      id: currentTime,
      userId: MyDataModel.getInstance().id,
      status: 'sended',
      type: 'img',
      createdAt: formattedTime,
      messageState: MessageState.sending,
      albums: AlbumsEntity(file: path, isLocal: true),
      replay: di<ToggleAppBarBloc>().state.replay == null
          ? null
          : ReplayEntity(
              messageId: int.parse(
                  '${di<ToggleAppBarBloc>().state.replay?.messageId}'),
              message: di<ToggleAppBarBloc>().state.replay?.message,
              messageUserId:
                  int.parse('${di<ToggleAppBarBloc>().state.replay?.senderId}'),
              messageType: di<ToggleAppBarBloc>().state.replay?.messageType,
              albums: AlbumsEntity(file: path, isLocal: true),
            ),
    );
    di<ToggleAppBarBloc>().add(const InitAppBarEvent());
    di<FetchMessagesBloc>().add(
      AddMessageLocalEvent(message: messagesEntity),
    );
  }

  void _message(TextEditingController message) {
    if (message.text.trim().isEmpty) return;
    di<SendMessagesBloc>().add(
      SendMessagesEvent(
        userId: widget.parameter.userId,
        isNotFriend: widget.parameter.isNotFriend,
        messageId: di<ToggleAppBarBloc>().state.replay?.messageId,
        message: message.text,
      ),
    );
    String formattedTime = DateFormat('hh:mm:ss a').format(DateTime.now());
    int currentTime = DateTime.now().millisecondsSinceEpoch;

    MessagesEntity messagesEntity = MessagesEntity(
      id: currentTime,
      message: message.text,
      userId: MyDataModel.getInstance().id,
      status: 'sended',
      createdAt: formattedTime,
      albums: AlbumsEntity(
        file: '${di<ToggleAppBarBloc>().state.replay?.url}',
        isLocal: true,
      ),
      messageState: MessageState.sending,
      replay: di<ToggleAppBarBloc>().state.replay == null
          ? null
          : ReplayEntity(
              messageId: int.parse(
                  '${di<ToggleAppBarBloc>().state.replay?.messageId}'),
              message: di<ToggleAppBarBloc>().state.replay?.message,
              messageUserId:
                  int.parse('${di<ToggleAppBarBloc>().state.replay?.senderId}'),
              messageType: di<ToggleAppBarBloc>().state.replay?.messageType,
              albums: AlbumsEntity(
                file: '${di<ToggleAppBarBloc>().state.replay?.url}',
                isLocal: true,
              ),
            ),
    );

    di<FetchMessagesBloc>().add(AddMessageLocalEvent(message: messagesEntity));
  }

  Future<void> _voice() async {
    if (!(await Methods.isCheckInternet())) {
      Methods.showToast(context,
          isError: true, message: StringManager.internetConnection.tr());
      return;
    }

    di<SendMessagesBloc>().add(
      SendMessagesEvent(
        userId: widget.parameter.userId,
        isNotFriend: widget.parameter.isNotFriend,
        xFile: di<TextFieldBloc>().state.voice,
        messageId: di<ToggleAppBarBloc>().state.replay?.messageId,
      ),
    );
    String formattedTime = DateFormat('hh:mm:ss a').format(DateTime.now());
    int currentTime = DateTime.now().millisecondsSinceEpoch;

    final MessagesEntity messagesEntity = MessagesEntity(
      id: currentTime,
      userId: MyDataModel.getInstance().id,
      status: 'sended',
      type: 'voice',
      createdAt: formattedTime,
      messageState: MessageState.sending,
      albums: AlbumsEntity(
        file: "${di<TextFieldBloc>().state.voice?.path}",
        isLocal: true,
      ),
      replay: di<ToggleAppBarBloc>().state.replay == null
          ? null
          : ReplayEntity(
              messageId: int.parse(
                  '${di<ToggleAppBarBloc>().state.replay?.messageId}'),
              message: di<ToggleAppBarBloc>().state.replay?.message,
              messageUserId:
                  int.parse('${di<ToggleAppBarBloc>().state.replay?.senderId}'),
              messageType: di<ToggleAppBarBloc>().state.replay?.messageType,
              albums: AlbumsEntity(
                file: "${di<TextFieldBloc>().state.voice?.path}",
                isLocal: true,
              ),
            ),
    );
    di<ToggleAppBarBloc>().add(const InitAppBarEvent());
    di<FetchMessagesBloc>().add(
      AddMessageLocalEvent(message: messagesEntity),
    );
  }
}

class _VoiceBoxBody extends StatelessWidget {
  const _VoiceBoxBody({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 400),
      child: di<TextFieldBloc>().state.isRecording
          ? Container(
              height: 50.h,
              padding: context.paddingAll(3),
              decoration: BoxDecoration(
                color: ColorManager.offWhite,
                borderRadius: 8.radius,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: IconButton(
                      onPressed: () {
                        di<TextFieldBloc>().toggleRecorder();
                      },
                      icon: const Icon(
                        Icons.close_outlined,
                        color: ColorManager.redAccount,
                      ),
                    ),
                  ),

                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: IconButton(
                      onPressed: () {
                        di<TextFieldBloc>().pauseOrResumeRecorder();
                      },
                      icon: Icon(
                        di<TextFieldBloc>().state.isPaused
                            ? Icons.play_arrow
                            : Icons.pause,
                        color: ColorManager.redAccount,
                      ),
                    ),
                  ),
                  10.wBox,
                  Expanded(
                    flex: 8,
                    child: AudioWaveforms(
                      enableGesture: true,
                      size: Size(MediaQuery.sizeOf(context).width, 45.h),
                      recorderController:
                          di<TextFieldBloc>().state.recordController,
                      waveStyle: const WaveStyle(
                        waveColor: ColorManager.black,
                        extendWaveform: true,
                        showMiddleLine: false,
                      ),
                    ),
                  ),
                  10.wBox,
                  Expanded(
                    flex: 2,
                    child: TextWidget(
                      Methods.convertSecondsToMinutesAndSeconds(
                        di<TextFieldBloc>().state.counter,
                      ),
                      style:
                          context.bodyMedium.colorExt(ColorManager.blackColor),
                    ),
                  ),
                  30.wBox,
                  // IconButton.filled(
                  //   onPressed: () {
                  //     di<FetchMessagesBloc>().toggleRecorder();
                  //     onTap.call();
                  //   },
                  //   style: TextButton.styleFrom(
                  //     padding: context.paddingZero(),
                  //     minimumSize: Size(45.w, 45.h),
                  //     backgroundColor: ColorManager.darkGreenChat,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: 30.radius,
                  //       side: BorderSide.none,
                  //     ),
                  //   ),
                  //   icon: Transform.rotate(
                  //     angle: Methods().isLanguageArabic ? -4.5 : 4.5,
                  //     child: Image.asset(
                  //       AssetsManager.send,
                  //       height: 23.5.h,
                  //       width: 23.5.w,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _ReplayBoxBody extends StatelessWidget {
  const _ReplayBoxBody({required this.state, required this.name});

  final ToggleAppBarState state;
  final String name;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 400),
      child: di<ToggleAppBarBloc>().state.isReplying
          ? Container(
              margin: context.paddingSymmetric(horizontal: 0),
              padding: context.paddingAll(7.5),
              color: ColorManager.white,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4.w,
                    height: 40.h,
                    color: ColorManager.blue,
                    margin: context.paddingAll(7.5),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextWidget(
                          Methods.isMe('${state.replay?.senderId}')
                              ? StringManager.you.tr()
                              : name,
                          style: context.bodyMedium.w600
                              .colorExt(ColorManager.blue),
                        ),
                        5.hBox,
                        state.replay?.messageType == "img"
                            ? Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.photo,
                                    size: 14.h,
                                    color: ColorManager.grey,
                                  ),
                                  3.5.wBox,
                                  TextWidget(
                                    StringManager.photo.tr(),
                                    style: context.bodyMedium
                                        .size(15)
                                        .colorExt(ColorManager.greyTextColor),
                                  ),
                                ],
                              )
                            : state.replay?.messageType == 'voice'
                                ? Row(
                                    children: [
                                      Icon(
                                        CupertinoIcons.mic_fill,
                                        size: 14.h,
                                        color: ColorManager.grey,
                                      ),
                                      3.5.wBox,
                                      TextWidget(
                                        StringManager.voice.tr(),
                                        style: context.bodyMedium
                                            .size(15)
                                            .colorExt(
                                                ColorManager.greyTextColor),
                                      ),
                                    ],
                                  )
                                : state.replay?.messageType == 'video'
                                    ? Row(
                                        children: [
                                          Icon(
                                            CupertinoIcons.video_camera_solid,
                                            size: 14.h,
                                            color: ColorManager.grey,
                                          ),
                                          3.5.wBox,
                                          TextWidget(
                                            StringManager.video.tr(),
                                            style: context.bodyMedium
                                                .size(15)
                                                .colorExt(
                                                    ColorManager.greyTextColor),
                                          ),
                                        ],
                                      )
                                    : TextWidget(
                                        '${state.replay?.message}',
                                        style: context.bodyMedium.colorExt(
                                            ColorManager.greyTextColor),
                                      ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: ColorManager.redAccount,
                    ),
                    onPressed: () => di<ToggleAppBarBloc>()
                      ..add(const ShowReplayBoxEvent(isReplying: false))
                      ..add(const InitAppBarEvent()),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

// class _EmojeBoxBody extends StatelessWidget {
//   const _EmojeBoxBody({required this.controller});
//
//   final TextEditingController controller;
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedSize(
//       duration: const Duration(milliseconds: 400),
//       child: di<ToggleAppBarBloc>().state.isShowEmoje
//           ? Offstage(
//               offstage: !di<ToggleAppBarBloc>().state.isShowEmoje,
//               child: EmojiPicker(
//                 textEditingController: controller,
//                 config: Config(
//                   height: 250.h,
//                   checkPlatformCompatibility: true,
//                   viewOrderConfig: const ViewOrderConfig(),
//                   skinToneConfig: const SkinToneConfig(
//                     dialogBackgroundColor: Color(0xFF2B2B2B),
//                     indicatorColor: ColorManager.transparent,
//                   ),
//                   categoryViewConfig: const CategoryViewConfig(
//                     backgroundColor: Color(0xFF2B2B2B),
//                   ),
//                   bottomActionBarConfig: const BottomActionBarConfig(
//                     backgroundColor: Color(0xFF2B2B2B),
//                     buttonColor: ColorManager.primary,
//                     showBackspaceButton: false,
//                     showSearchViewButton: false,
//                   ),
//                 ),
//               ),
//             )
//           : const SizedBox.shrink(),
//     );
//   }
// }
