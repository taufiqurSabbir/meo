import 'package:general/src/features/chats/presentation/chats/view/components/tab_bar_body.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/chats/presentation/friends/view/friends_page.dart';

part 'widgets/tab_bar_item_widget.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> with TickerProviderStateMixin {
  late final TabController controller;

  @override
  void initState() {
    di<FetchUsersChatBloc>().add(const AddChatUsersListenerEvent(userId: ''));
    controller = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    di<FetchUsersChatBloc>()
        .add(const RemoveChatUsersListenerEvent(userId: ''));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundImgWidget(
      child: Scaffold(
        backgroundColor: ColorManager.transparent,
        body: SafeArea(
          child: Column(
            children: [
              ConstantsManager.isTempoApp ? 6.hBox : 10.hBox,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TabBarBody(controller: controller),
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, Routes.searchScreen);
                    },
                    child: Padding(
                      padding: context.paddingOnly(end: 10),
                      child: Image.asset(
                        AssetsManager.searchIcon,
                        height: 25.h,
                        width: 25.w,
                        color: ColorManager.headerColor,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: controller,
                  children: [
                    RefreshIndicatorWidget(
                      onRefresh: () async => di<FetchUsersChatBloc>().add(
                        const GetChatUsersEvent(
                            userId: '', isRefresh: true, isLoading: false),
                      ),
                      child: SingleChildScrollView(
                        padding: context.paddingSymmetric(horizontal: 10),
                        physics: const AlwaysScrollableScrollPhysics(),
                        controller:
                            di<FetchUsersChatBloc>().state.scrollController,
                        child: Column(
                          children: [
                            10.hBox,
                            TabBarItemWidget(
                              onTap: () {
                                context.pushNamedRoute(
                                    Routes.notificationScreen,
                                    arguments: 2);
                              },
                              image: AssetsManager.notificationSystem,
                              text: StringManager.notification.tr(),
                              subtitle: StringManager.subTitleNotification.tr(),
                            ),
                            2.hBox,
                            TabBarItemWidget(
                              onTap: () {
                                context.pushNamedRoute(
                                    Routes.officialMessageScreen);
                              },
                              image: AssetsManager.officialMessage,
                              text: StringManager.team.tr(),
                              subtitle: StringManager.subTitleOfficial.tr(),
                            ),
                            TabBarItemWidget(
                              onTap: () {
                                context.pushNamedRoute(
                                  Routes.chatRequestPage,
                                );
                              },
                              image: AssetsManager.friendRequest,
                              text: StringManager.friendRequest.tr(),
                              subtitle:
                                  StringManager.subTitleFriendRequest.tr(),
                            ),
                            3.hBox,
                            BlocBuilder<GroupMassageBloc, GroupMessageStates>(
                              bloc: di<GroupMassageBloc>(),
                              builder: (context, state) {
                                return TabBarItemWidget(
                                  onTap: () {
                                    context.pushNamedRoute(
                                      Routes.groupChatScreen,
                                    );
                                  },
                                  height: 58.h,
                                  width: 58.h,
                                  image: AssetsManager.groupChat,
                                  text: StringManager.groupChat.tr(),
                                  subtitle: (state.getGroupMessage ?? [])
                                              .isNotEmpty &&
                                          state.getGroupMessage != null
                                      ? state.getGroupMessage![0]
                                              .groupMessage ??
                                          ''
                                      : StringManager.groupChat.tr(),
                                  endWidget: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      TextWidget(
                                          (state.getGroupMessage ?? [])
                                                      .isNotEmpty &&
                                                  state.getGroupMessage != null
                                              ? state.getGroupMessage![0]
                                                      .messageCreatedAt
                                                      ?.split(' ')[1] ??
                                                  ''
                                              : '',
                                          style: context.bodySmall.colorExt(
                                              ColorManager.lightBlackChat)),
                                      TextWidget(
                                        (state.getGroupMessage ?? [])
                                                    .isNotEmpty &&
                                                state.getGroupMessage != null
                                            ? state.getGroupMessage![0]
                                                    .messageCreatedAt
                                                    ?.split(' ')[0] ??
                                                ''
                                            : '',
                                        style: context.bodySmall.colorExt(
                                          ColorManager.lightBlackChat,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            3.hBox,
                            BlocBuilder<FetchUsersChatBloc, GetUsersChatState>(
                              bloc: di<FetchUsersChatBloc>(),
                              builder: (context, state) {
                                return HandlingDataWidget(
                                  needLoadingWidget: true,
                                  reqState: state.reqState,
                                  title: StringManager.noChats.tr(),
                                  subTitle: StringManager.noChatsMsg.tr(),
                                  child: Skeletonizer(
                                    enabled:
                                        state.reqState == RequestState.loading,
                                    child: ListView.builder(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      padding: context.paddingZero(),
                                      itemCount:
                                          state.reqState == RequestState.loading
                                              ? 5
                                              : state.data.length,
                                      itemBuilder: (__, index) {
                                        if (state.reqState ==
                                                RequestState.loading ||
                                            state.data.isEmpty) {
                                          return Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 40.w,
                                                height: 40.h,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[300],
                                                  shape: BoxShape.circle,
                                                ),
                                                margin:
                                                    context.paddingOnly(end: 8),
                                                child: Container(
                                                  width: 40.w,
                                                  height: 40.h,
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[300],
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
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
                                          );
                                        } else {
                                          return ChatRoomCard(
                                            isLoading: state.reqState.isLoading,
                                            userChatEntity: state.data[index],
                                            onLongPress: () => _deleteChat(
                                                context, state, index),
                                            isMe: '${state.data[index].lastMessage.senderId}' ==
                                                '${MyDataModel.getInstance().id}',
                                            onTap: () {
                                              di<FetchUsersChatBloc>().add(
                                                UpdateTotalMessages(
                                                  userId: state
                                                      .data[index].userId
                                                      .toString(),
                                                  isIncreased: false,
                                                ),
                                              );
                                              Navigator.pushNamed(
                                                context,
                                                Routes.messages,
                                                arguments: MessagesParameter(
                                                  inRoom:
                                                      state.data[index].inRoom,
                                                  hasColorName: state
                                                      .data[index].hasColorName,
                                                  name: state.data[index].name,
                                                  image:
                                                      state.data[index].image,
                                                  userId:
                                                      '${state.data[index].userId}',
                                                ),
                                              );
                                            },
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const FriendsPage(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<dynamic> _deleteChat(
    BuildContext context,
    GetUsersChatState state,
    int index,
  ) {
    return showDialog(
      context: context,
      builder: (_) => AnimatedDialog(
        title: StringManager.deleteChatTitle.tr(),
        description: StringManager.deleteChatSubTitle.tr(),
        conText: StringManager.done.tr(),
        onTap: () {
          di<DeleteChatBloc>().add(
            DeleteChatEvent(userId: state.data[index].userId),
          );
          di<FetchUsersChatBloc>().add(
            RemoveLocalChatUserEvent(
              chatId: state.data[index].chatId,
            ),
          );
          Navigator.pop(context);
        },
      ),
    );
  }
}
