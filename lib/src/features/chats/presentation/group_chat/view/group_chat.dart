// ignore_for_file: must_be_immutable

import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/chats/presentation/group_chat/bloc/group_toggle_app_bar/group_toggle_app_bar_bloc.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';

class GroupChatScreen extends StatefulWidget {
  GroupChatScreen({super.key});

  int page = 1;
  int isFirst = 0;
  List<GroupChatModel>? tempData;

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  TextEditingController massageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  bool accepted = false;

  StreamController<GroupChatModel> groupChatsStreamController =
      StreamController<GroupChatModel>();

  @override
  void initState() {
    if (di<ToggleGroupAppBarBloc>().state.isShowRoomCard != true) {
      di<ToggleGroupAppBarBloc>()
          .add(const ShowGroupRoomCardEvent(isShowRoomCard: true));
    }
    groupChatsStreamController.stream.listen((event) {
      di<GroupMassageBloc>().add(GetGroupChatMessageReelTime(
        message: event,
      ));
    });
    scrollController.addListener(scrollListener);
    if (!di<GroupMassageBloc>().state.reqStateData.isLoaded) {
      di<GroupMassageBloc>().add(GetGroupMassageEvent());
    }

    super.initState();
  }

  @override
  void dispose() {
    di<ToggleGroupAppBarBloc>().add(const InitGroupAppBarEvent());
    groupChatsStreamController.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !di<ToggleGroupAppBarBloc>().state.isToggle,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && di<ToggleGroupAppBarBloc>().state.isToggle) {
          di<ToggleGroupAppBarBloc>()
              .add(const ToggleGroupAppBarEvent(isToggle: false));
        }
      },
      child: BlocConsumer<GroupMassageBloc, GroupMessageStates>(
        bloc: di<GroupMassageBloc>(),
        listener: (context, stateMassage) {
          if (stateMassage.reqStateSend.isError) {
            Methods.showToast(
              context,
              message: NetworkExceptions.getErrorMessage(stateMassage.error!),
              isError: true,
            );
            di<GroupMassageBloc>().add(ResetAllStatEvent());
          }
        },
        builder: (context, stateMassage) {
          return BlocBuilder<ToggleGroupAppBarBloc, ToggleGroupAppBarState>(
            bloc: di<ToggleGroupAppBarBloc>(),
            builder: (context, __) {
              return Scaffold(
                appBar: AppBarWidget(
                  backgroundColor: ColorManager.white,
                  title: __.isToggle == true
                      ? _SelectedAppBarBody(bloc: di<ToggleGroupAppBarBloc>())
                      : StringManager.groupChat,
                ),
                body: HandlingDataWidget(
                  needLoadingWidget: true,
                  reqState: stateMassage.reqStateData,
                  title: StringManager.noMessages.tr(),
                  subTitle: StringManager.noMessagesMsg.tr(),
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: context.paddingSymmetric(
                            horizontal: (stateMassage.getGroupMessage ?? '')
                                .toString()
                                .isEmpty
                                ? 0
                                : 0.0,
                            vertical: 0,
                          ),
                          child: Column(
                            children: [
                              if ((stateMassage.getGroupMessage ?? '')
                                  .toString()
                                  .isEmpty &&
                                  stateMassage.reqStateData !=
                                      RequestState.loading)
                                Container(
                                  color: ColorManager.black,
                                  width: ScreenUtil().screenWidth,
                                  height: 780.h,
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: 200.h,
                                        child:
                                        Image.asset(AssetsManager.logo),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Expanded(
                                  child: Skeletonizer(
                                    enabled: stateMassage.reqStateData ==
                                        RequestState.loading,
                                    child: ListView.builder(
                                      controller: scrollController,
                                      shrinkWrap: false,
                                      itemCount: stateMassage.reqStateData ==
                                          RequestState.loading
                                          ? 5
                                          : (di<GroupMassageBloc>()
                                          .isLoadingMore
                                          ? stateMassage.getGroupMessage!
                                          .length +
                                          1
                                          : stateMassage
                                          .getGroupMessage!.length),
                                      reverse: true,
                                      itemBuilder: (context, index) {
                                        if (stateMassage.reqStateData ==
                                            RequestState.loading) {
                                          return Container(
                                            margin:
                                            context.paddingSymmetric(
                                                vertical: 10),
                                            child: Row(
                                              mainAxisAlignment: index %
                                                  2 ==
                                                  0
                                                  ? MainAxisAlignment.end
                                                  : MainAxisAlignment.start,
                                              children: [
                                                if (index % 2 != 0)
                                                  Container(
                                                    width: 40.w,
                                                    height: 40.h,
                                                    decoration:
                                                    BoxDecoration(
                                                      color:
                                                      Colors.grey[300],
                                                      shape:
                                                      BoxShape.circle,
                                                    ),
                                                    margin:
                                                    context.paddingOnly(
                                                        end: 8),
                                                  ),
                                                Container(
                                                  width: 200.w,
                                                  padding:
                                                  context.paddingAll(5),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[300],
                                                    borderRadius:
                                                    BorderRadius
                                                        .circular(5),
                                                  ),
                                                  child: const Column(
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,
                                                    children: [
                                                      TextWidget("user_name",isTranslate: false,),
                                                      TextWidget(
                                                          "message_from_user",isTranslate: false,),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        } else if (index <
                                            (stateMassage.getGroupMessage ?? [])
                                                .length) {
                                          final isLastMessage =
                                              (index == 0) ||
                                                  (stateMassage
                                                      .getGroupMessage![
                                                  index - 1]
                                                      .userId !=
                                                      stateMassage
                                                          .getGroupMessage![
                                                      index]
                                                          .userId);

                                          return MessageBubble(
                                            message: stateMassage
                                                .getGroupMessage![index],
                                            isSendByMe: stateMassage
                                                .getGroupMessage![index]
                                                .userId ==
                                                MyDataModel.getInstance()
                                                    .id,
                                            isLastMessage: isLastMessage,
                                          );
                                        } else {
                                          return Container(
                                            padding: context.paddingOnly(
                                                top: 50),
                                            margin:
                                            context.paddingSymmetric(
                                                vertical: 50),
                                            child: const Center(
                                              child:
                                              CircularProgressIndicator(),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Card(
                        color: ColorManager.offWhite,
                        elevation: 5,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: 10.radiusCircular,
                            topLeft: 10.radiusCircular,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topRight: 10.radiusCircular,
                              topLeft: 10.radiusCircular,
                            ),
                          ),
                          padding: context.paddingAll(10),
                          child: Column(
                            children: [
                              _ReplayBoxBody(
                                  state: __, name: __.replay?.name ?? ''),
                              Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: TextInputWidget(
                                      "${ChatsRemoteDataSourceImp.massagePrice} ${StringManager.sendMassageConins.tr()}",
                                      controller: massageController,
                                      isTappedOutside: false,
                                      hintStyle: context.bodyMedium
                                          .colorExt(
                                          ColorManager.lightBlackChat),
                                      textColor: ColorManager.blackColor,
                                      cursorColor: ColorManager.black,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: 30.radius,
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding:
                                      context.paddingSymmetric(
                                          horizontal: 15, vertical: 5),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: 30.radius,
                                        borderSide: BorderSide.none,
                                      ),
                                      fillColor: ColorManager.white,
                                      maxLines: 2,
                                    ),
                                  ),
                                  5.wBox,
                                  BlocBuilder<MyStoreBloc, MyStoreState>(
                                    bloc: di<MyStoreBloc>(),
                                    builder: (context, state) {
                                      return Container(
                                        margin: context.paddingAll(2),
                                        child: GestureDetector(
                                          onTap:  () {
                                            Methods.printLog('true');

                                            if (massageController.text
                                                .isNotEmpty &&
                                                state.reqState
                                                    .isLoaded &&
                                                state.myStore?.coins >
                                                    int.parse(
                                                        ChatsRemoteDataSourceImp
                                                            .massagePrice)) {
                                              di<GroupMassageBloc>().add(
                                                  PostGroupChatEvent(
                                                      message:
                                                      massageController
                                                          .text));
                                              di<GetSettingBloc>().state.settingModel?.groupBan==false?
                                              di<GroupMassageBloc>().add(
                                                  GetGroupChatMessageReelTime(
                                                      message:
                                                      GroupChatModel(
                                                        groupMessage:
                                                        massageController
                                                            .text,
                                                        messageCreatedAt:
                                                        DateTime.now()
                                                            .toString(),
                                                        uuid: MyDataModel
                                                            .getInstance()
                                                            .uuid,
                                                        name: MyDataModel
                                                            .getInstance()
                                                            .name,
                                                        profile: MyDataModel
                                                            .getInstance()
                                                            .profile,
                                                        userId: MyDataModel
                                                            .getInstance()
                                                            .id,
                                                        replay: di<ToggleGroupAppBarBloc>()
                                                            .state
                                                            .replay ==
                                                            null
                                                            ? null
                                                            : GroupReplayEntity(
                                                          messageId:
                                                          int.parse(
                                                              '${di<ToggleGroupAppBarBloc>().state.replay?.messageId}'),
                                                          groupMessage: di<
                                                              ToggleGroupAppBarBloc>()
                                                              .state
                                                              .replay
                                                              ?.groupMessage,
                                                          name: di<
                                                              ToggleGroupAppBarBloc>()
                                                              .state
                                                              .replay
                                                              ?.name,
                                                          groupImage: di<
                                                              ToggleGroupAppBarBloc>()
                                                              .state
                                                              .replay
                                                              ?.groupImage,
                                                          userId: int.parse(
                                                              '${di<ToggleGroupAppBarBloc>().state.replay?.userId}'),
                                                        ),
                                                      )))
                                              :null;

                                              massageController.text =
                                              '';
                                            } else if (massageController
                                                .text.isEmpty) {
                                              Methods.showToast(
                                                context,
                                                message: StringManager
                                                    .messageRequired
                                                    .tr(),
                                              );
                                            } else {
                                              Methods.showToast(
                                                  context,
                                                  isError: true,
                                                  message:
                                                  StringManager
                                                      .goRecharge
                                                      .tr());
                                              Navigator.pushNamed(
                                                  context,
                                                  Routes.coinsPage);
                                            }
                                          },
                                          child: Container(
                                            padding: context.paddingAll(10),
                                            margin: context.paddingAll(2),
                                            decoration: BoxDecoration(
                                                color: ColorManager
                                                    .primary,
                                                shape: BoxShape.circle),
                                            child: Transform.rotate(
                                              angle:
                                              Methods.getLang() == 'en'
                                                  ? 0
                                                  : 3.14 / 0.7,
                                              child: Image.asset(
                                                AssetsManager.send,
                                                height: 18.h,
                                                width: 18.w,
                                                color: ColorManager.white,
                                                scale: 3,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      widget.page++;
      di<GroupMassageBloc>().add(
        GetMoreGroupMassageEvent(page: '${widget.page}'),
      );
    }
  }
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isSendByMe,
    required this.isLastMessage,
  });

  final GroupChatEntity message;
  final bool isSendByMe;
  final bool isLastMessage;

  @override
  Widget build(BuildContext context) {
    final isLoading = di<GroupMassageBloc>().state.reqStateSend.isLoading;
    return GestureDetector(
      onTap: isLoading ? null : () => _onTap(),
      onLongPress: isLoading ? null : () => _onLongPress(),
      child: Container(
        margin: context.paddingOnly(top: 15),
        color: di<ToggleGroupAppBarBloc>()
                    .state
                    .messageSelectionMap[
                        message.messageId] // todo: use message id
                    ?.isSelected ==
                true
            ? Methods.isMe('${message.userId}')
                ? ColorManager.grey.withValues(alpha: (0.3))
                : ColorManager.secondaryColor.withValues(alpha: (0.3))
            : ColorManager.transparent,
        child: Column(
          children: [
            TextWidget(
              isTranslate: false,
              message.messageCreatedAt != null
                  ? DateFormat("yyyy-MM-dd h:mm a")
                      .format(DateTime.parse(message.messageCreatedAt!))
                  : "",
              style: context.bodySmall
                  .colorExt(di<ToggleGroupAppBarBloc>()
                              .state
                              .messageSelectionMap[
                                  message.messageId] // todo: use message id
                              ?.isSelected ==
                          true
                      ? Methods.isMe('${message.userId}')
                          ? ColorManager.grey
                          : ColorManager.secondaryColor
                      : ColorManager.timeColor)
                  .size(13),
            ),
            Row(
              mainAxisAlignment: Methods.getLang() == 'ar'
                  ? (message.userId == MyDataModel.getInstance().id
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.end)
                  : message.userId == MyDataModel.getInstance().id
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
              children: [
                //if (message.userId == MyDataModel.getInstance().id && Methods.getLang() == 'en')
                //  const Spacer(),
                Directionality(
                  textDirection: message.userId == MyDataModel.getInstance().id
                      ? ui.TextDirection.rtl
                      : ui.TextDirection.ltr,
                  child: Container(
                    margin:
                        context.paddingSymmetric(vertical: 10, horizontal: 20),
                    child: GroupChatRow(
                      isSendByMe:
                          message.userId == MyDataModel.getInstance().id,
                      userData: message,
                      isLastMessage: isLastMessage,
                      isErrorMessage: message.isErrorMessage,
                    ),
                  ),
                ),
                //if (message.userId != MyDataModel.getInstance().id && Methods.getLang() == 'ar')
                // const Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onTap() {
    if (di<ToggleGroupAppBarBloc>().state.counter > 0) {
      di<ToggleGroupAppBarBloc>().add(
        SelectedGroupMessagesEvent(
          messageId: message.messageId != null ? "${message.messageId}" : "-1",
          message: '${message.groupMessage}',
          groupChatEntity: message,
          url: message.groupImage == null
              ? ''
              : EndPoints.getImage(message.groupImage ?? ""),
          senderId: '${message.userId}',
          messageType: (message.groupImage ?? '') != '' ? 'img' : 'text',
        ),
      );
    }
  }

  void _onLongPress() {
    di<ToggleGroupAppBarBloc>()
        .add(const ToggleGroupAppBarEvent(isToggle: true));
    di<ToggleGroupAppBarBloc>().add(
      SelectedGroupMessagesEvent(
        messageId: message.messageId != null ? '${message.messageId}' : '-1',
        groupChatEntity: message,
        message: '${message.groupMessage}',
        url: message.groupImage == null
            ? ''
            : EndPoints.getImage(message.groupImage ?? ""),
        senderId: '${message.userId}',
        messageType: (message.groupImage ?? '') != '' ? 'img' : 'text',
      ),
    );
  }
}

class _ReplayBoxBody extends StatelessWidget {
  const _ReplayBoxBody({required this.state, required this.name});

  final ToggleGroupAppBarState state;
  final String name;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 400),
      child: di<ToggleGroupAppBarBloc>().state.isReplying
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
                          isTranslate: false,

                          Methods.isMe('${state.replay?.userId}')
                              ? StringManager.you
                              : state.replay?.name ?? '',
                          style: context.bodyMedium.w600
                              .colorExt(ColorManager.blue),
                        ),
                        5.hBox,
                        (state.replay?.groupImage ?? '') != ""
                            ? Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.photo,
                                    size: 14.h,
                                    color: ColorManager.white,
                                  ),
                                  3.5.wBox,
                                  TextWidget(
                                    StringManager.photo,
                                    style: context.bodyMedium
                                        .size(15)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                ],
                              )
                            : TextWidget(
                          isTranslate: false,

                          '${state.replay?.groupMessage}',
                                style: context.bodyMedium
                                    .colorExt(ColorManager.greyTextColor),
                              ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: ColorManager.redAccount,
                    ),
                    onPressed: () => di<ToggleGroupAppBarBloc>()
                      ..add(const ShowGroupReplayBoxEvent(isReplying: false))
                      ..add(const InitGroupAppBarEvent()),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _SelectedAppBarBody extends StatelessWidget {
  const _SelectedAppBarBody({required this.bloc});

  final ToggleGroupAppBarBloc bloc;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextWidget(
          isTranslate: false,

          '${bloc.state.counter}',
          style: context.bodyLarge.w600,
        ),
        const Spacer(),
        if (bloc.state.counter == 1) ...{
          IconButton(
            onPressed: () =>
                bloc.add(const ShowGroupReplayBoxEvent(isReplying: true)),
            icon: Icon(
              CupertinoIcons.reply_all,
              color: ColorManager.black,
              size: 24.0.h,
            ),
          ),
        },
      ],
    );
  }
}
