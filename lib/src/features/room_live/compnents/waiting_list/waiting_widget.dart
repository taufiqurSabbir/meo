import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/core/widgets/level_container.dart';
import 'package:general/src/core/widgets/male_female_icon.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/room_header/room_information/user_row_widget.dart'
    show UserRowWidget;
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/zego/zego_uikit/src/services/defines/user.dart';

class WaitingWidget extends StatelessWidget {
  final List<int> users;

  const WaitingWidget({super.key, required this.users});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Container(
        width: MediaQuery.sizeOf(context).width,
        height: 450.h,
        decoration: BoxDecoration(
          color: ColorManager.white,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(15.r),
            topLeft: Radius.circular(15.r),
          ),
        ),
        child: Column(
          children: [
            /// Tabs
            TabBar(
              labelColor: Colors.black,
              unselectedLabelColor: Colors.black,
              indicatorColor: Colors.black,
              dividerColor: Colors.transparent,
              tabs: [
                Tab(text: StringManager.invitation.tr()),
                Tab(text: StringManager.visitors.tr()),
              ],
            ),

            Expanded(
              child: TabBarView(
                children: [
                  /// Tab 1 - waitingInvitationUsers
                  ValueListenableBuilder<List<int>>(
                    valueListenable: MainController.waitingInvitationUsers,
                    builder: (context, users, child) {
                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          return FutureBuilder<Map<int, UserInRoomModel>>(
                            future: getUsersByIds(users),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  index == 0) {
                                return Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(20.h),
                                    child: const CircularProgressIndicator(),
                                  ),
                                );
                              } else if (snapshot.hasError) {
                                return const Center(
                                    child: Text('Error loading user data'));
                              } else if (!snapshot.hasData) {
                                return const SizedBox();
                              }

                              final user = snapshot.data?[users[index]] ??
                                  const UserInRoomModel();

                              if (MainController.invitedUsers.value
                                  .contains(user.id)) {
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  users.remove(user.id);
                                  MainController.waitingInvitationUsers
                                      .notifyListeners();
                                });
                                return const SizedBox();
                              }

                              return _buildUserRow(context, user, users);
                            },
                          );
                        },
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 20.h),
                        itemCount: users.length,
                      );
                    },
                  ),

                  /// Tab 2 - visitors list
                  ValueListenableBuilder<Set<int>>(
                    valueListenable: MainController.usersInRoom,
                    builder: (context, users, _) {
                      final visitors = users
                          .where((id) =>
                              id !=
                                  RoomData
                                      .instance.room.ownerId && // remove owner
                              !MainController.invitedUsers.value
                                  .contains(id)) // remove invited users
                          .map((id) => ZegoUIKitUser(
                                id: id.toString(),
                                name: "",
                              ))
                          .toList();

                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: visitors.length,
                        separatorBuilder: (context, state) {
                          return Container(
                            color: ColorManager.grey.withValues(alpha: 0.1),
                            height: 1.h,
                            width: ScreenUtil().screenWidth,
                          );
                        },
                        itemBuilder: (context, index) {
                          final userId = int.parse(visitors[index].id);
                          final cachedUser = UsersCache().getUser(userId);

                          if (cachedUser != null) {
                            return UserRowWidget(
                              isAdmin: false,
                              idImage: cachedUser.idImage ?? "",
                              imageColorEntity: cachedUser.imageColorEntity,
                              specialId: cachedUser.specialId,
                              ownerId:
                                  RoomData.instance.room.ownerId.toString(),
                              frame: cachedUser.frame ?? "",
                              vip: cachedUser.vipImage ?? "",
                              image: cachedUser.image ?? "",
                              name: cachedUser.name ?? "",
                              id: visitors[index].id,
                              gender: cachedUser.gender ?? 1,
                              senderImage: cachedUser.senderLevelImage ?? "",
                              receiverImage:
                                  cachedUser.receiverLevelImage ?? "",
                              age: cachedUser.age ?? 0,
                              uuid: cachedUser.uuid ?? "",
                              coloredName: cachedUser.vipColorName != null &&
                                      (cachedUser.vipColorName?.isNotEmpty ==
                                          true)
                                  ? Color(
                                      int.parse(
                                          '${cachedUser.vipColorName?.replaceFirst('#', '0xff')}'),
                                    )
                                  : ColorManager.black,
                              actionButton: StreamBuilder<int>(
                                stream: Stream.periodic(
                                    const Duration(seconds: 1), (_) {
                                  final cooldown =
                                      MainController.inviteCooldowns[userId];
                                  if (cooldown == null) return 0;
                                  final remaining = cooldown
                                      .difference(DateTime.now())
                                      .inSeconds;
                                  return remaining > 0 ? remaining : 0;
                                }),
                                builder: (context, snapshot) {
                                  final seconds = snapshot.data ?? 0;
                                  if (seconds <= 0) {
                                    return ButtonWidget(
                                      width: 75.w,
                                      height: 25.h,
                                      titleColor: Colors.white,
                                      onPressed: () {
                                        if (MainController
                                                .invitedUsers.value.length <
                                            2) {
                                          MainController
                                                  .inviteCooldowns[userId] =
                                              DateTime.now().add(
                                                  const Duration(minutes: 2));

                                          MainController().sendRTM(map: {
                                            "action": "invite",
                                            "userId": int.parse(
                                              visitors[index].id,
                                            ),
                                            "userName": visitors[index].name,
                                          });
                                          context.popRoute();
                                        } else {
                                          Methods.showToast(
                                            context,
                                            isError: true,
                                            message:
                                                'you can\'t accept more than 3 lives',
                                          );
                                        }
                                      },
                                      title: StringManager.invite.tr(),
                                    );
                                  }
                                  final min = (seconds ~/ 60)
                                      .toString()
                                      .padLeft(2, '0');
                                  final sec =
                                      (seconds % 60).toString().padLeft(2, '0');
                                  return Text('$min:$sec',
                                      style: TextStyle(color: Colors.grey));
                                },
                              ),
                            );
                          } else {
                            return FutureBuilder<Map<int, UserInRoomModel>>(
                              future: getUsersByIds([userId]),
                              builder: (context, snapshot) {
                                final fetchedUser = snapshot.data?[userId] ??
                                    const UserInRoomModel();

                                return UserRowWidget(
                                  isAdmin: false,
                                  idImage: fetchedUser.idImage ?? "",
                                  imageColorEntity:
                                      fetchedUser.imageColorEntity,
                                  specialId: fetchedUser.specialId,
                                  ownerId:
                                      RoomData.instance.room.ownerId.toString(),
                                  frame: fetchedUser.frame ?? "",
                                  vip: fetchedUser.vipImage ?? "",
                                  image: fetchedUser.image ?? "",
                                  name: fetchedUser.name ?? "",
                                  id: visitors[index].id,
                                  gender: fetchedUser.gender ?? 1,
                                  senderImage:
                                      fetchedUser.senderLevelImage ?? "",
                                  receiverImage:
                                      fetchedUser.receiverLevelImage ?? "",
                                  age: fetchedUser.age ?? 0,
                                  uuid: fetchedUser.uuid ?? "",
                                  coloredName:
                                      fetchedUser.vipColorName != null &&
                                              (fetchedUser.vipColorName
                                                      ?.isNotEmpty ==
                                                  true)
                                          ? Color(
                                              int.parse(
                                                  '${fetchedUser.vipColorName?.replaceFirst('#', '0xff')}'),
                                            )
                                          : ColorManager.black,
                                  actionButton: StreamBuilder<int>(
                                    stream: Stream.periodic(
                                        const Duration(seconds: 1), (_) {
                                      final cooldown = MainController
                                          .inviteCooldowns[userId];
                                      if (cooldown == null) return 0;
                                      final remaining = cooldown
                                          .difference(DateTime.now())
                                          .inSeconds;
                                      return remaining > 0 ? remaining : 0;
                                    }),
                                    builder: (context, snapshot) {
                                      final seconds = snapshot.data ?? 0;
                                      if (seconds <= 0) {
                                        return ButtonWidget(
                                          width: 75.w,
                                          height: 25.h,
                                          titleColor: Colors.white,
                                          onPressed: () {
                                            if (MainController
                                                    .invitedUsers.value.length <
                                                2) {
                                              MainController
                                                      .inviteCooldowns[userId] =
                                                  DateTime.now().add(
                                                      const Duration(
                                                          minutes: 2));

                                              MainController().sendRTM(map: {
                                                "action": "invite",
                                                "userId": int.parse(
                                                  visitors[index].id,
                                                ),
                                                "userName":
                                                    visitors[index].name,
                                              });
                                              context.popRoute();
                                            } else {
                                              Methods.showToast(
                                                context,
                                                isError: true,
                                                message:
                                                    'you can\'t accept more than 3 lives',
                                              );
                                            }
                                          },
                                          title: StringManager.invite.tr(),
                                        );
                                      }
                                      final min = (seconds ~/ 60)
                                          .toString()
                                          .padLeft(2, '0');
                                      final sec = (seconds % 60)
                                          .toString()
                                          .padLeft(2, '0');
                                      return Text('$min:$sec',
                                          style: TextStyle(color: Colors.grey));
                                    },
                                  ),
                                );
                              },
                            );
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserRow(
    BuildContext context,
    UserInRoomModel user,
    List<int> users,
  ) {
    return GestureDetector(
      onTap: () {
        Methods().userProfileNavigator(
          context: context,
          userId: (user.id ?? 0).toString(),
        );
      },
      child: Row(
        children: [
          ImageViewWidget(
            shape: BoxShape.circle,
            width: 50.w,
            height: 50.h,
            url: user.image ?? "",
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 140.w,
                      minWidth: 10.w,
                    ),
                    child: Text(
                      user.name ?? "",
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  5.wBox,
                  if (user.age != 0)
                    MaleFemaleIcon(
                      maleOrFeamle: user.gender,
                      age: user.age,
                    ),
                ],
              ),
              5.hBox,
              Row(
                children: [
                  IdWithCopyIcon(
                    userId: user.uuid ?? "",
                    needCopyIcon: true,
                    mainAxisAlignment: MainAxisAlignment.start,
                    idColor: ColorManager.black,
                    idStyle: context.bodySmall.colorExt(ColorManager.black),
                  ),
                  10.wBox,
                  LevelContainer(
                    image: user.senderLevelImage,
                    width: 30.w,
                    height: 12.h,
                  ),
                  5.wBox,
                  LevelContainer(
                      image: user.receiverLevelImage,
                      width: 30.w,
                      height: 12.h),
                ],
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: Image.asset(
              "assets/icons/icons8-cancel-50.png",
              color: ColorManager.red,
              width: 30.w,
            ),
            onPressed: () {
              users.remove(user.id);
              MainController().sendRTM(map: {
                'action': 'host_reject_invitation',
                'userId': user.id,
              });
              MainController.waitingInvitationUsers.notifyListeners();
            },
          ),
          IconButton(
            icon: Image.asset(
              "assets/icons/icons8-accept-128.png",
              color: ColorManager.green,
              width: 30.w,
            ),
            onPressed: () {
              if (MainController.invitedUsers.value.length < 2) {
                MainController().sendRTM(map: {
                  'action': 'host_accept_invitation',
                  'userId': user.id,
                  'userName': user.name,
                });
                MainController.waitingInvitationUsers.value.remove(user.id);
                MainController.waitingInvitationUsers.notifyListeners();
              } else {
                Methods.showToast(
                  context,
                  isError: true,
                  message: 'you can\'t accept more than 3 lives',
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
