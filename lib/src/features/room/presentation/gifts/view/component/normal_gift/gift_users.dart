import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class GiftUser extends StatefulWidget {
  final List<ZegoUIKitUser> users;
  final String ownerId;

  const GiftUser({required this.users, required this.ownerId, super.key});

  static ValueNotifier<Map<int, SelectedObject>> userSelected =
      ValueNotifier<Map<int, SelectedObject>>({});
  static Map<int, ZegoUIKitUser> userOnMicsForGifts = <int, ZegoUIKitUser>{};
  static ValueNotifier<int> refreshGiftUsers = ValueNotifier<int>(0);

  @override
  GiftUserState createState() => GiftUserState();
}

class GiftUserState extends State<GiftUser> {
  late Map<int, UserInRoomModel> users = {};

  @override
  void initState() {
    super.initState();
    GiftUser.userSelected.value.clear();
    if (RoomData.instance.isError.value) {
      for (int i = 0; i < widget.users.length; i++) {
        GiftUser.userOnMicsForGifts.putIfAbsent(i, () => widget.users[i]);
      }
    }

    if (MainController.streamType.value != "audio") {
      _loadUsersData();
    }
  }

  Future<void> _loadUsersData() async {
    final sortedUsers = GiftUser.userOnMicsForGifts.values.toList()
      ..sort((a, b) {
        final seatA = ZegoUIKitPrebuiltLiveAudioRoomController()
            .seat
            .getSeatIndexByUserID(a.id);
        final seatB = ZegoUIKitPrebuiltLiveAudioRoomController()
            .seat
            .getSeatIndexByUserID(b.id);
        return seatA.compareTo(seatB);
      });

    final userIds = sortedUsers
        .map((user) => int.tryParse(user.id))
        .whereType<int>()
        .toList();

    final cachedUsers = <int, UserInRoomModel>{};
    final idsToFetch = <int>[];

    for (var id in userIds) {
      final cached = UsersCache().getUser(id);
      if (cached != null) {
        cachedUsers[id] = cached;
      } else {
        idsToFetch.add(id);
      }
    }

    final fetchedUsers =
        idsToFetch.isNotEmpty ? await getUsersByIds(idsToFetch) : {};

    setState(() {
      users = {...cachedUsers, ...fetchedUsers};
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingAll(4.0),
      child: SizedBox(
        height: 45.h,
        child: ValueListenableBuilder(
          valueListenable: GiftUser.refreshGiftUsers,
          builder: (context, value, child) {
            final sortedUsers = GiftUser.userOnMicsForGifts.values.toList()
              ..sort((a, b) {
                final seatA = ZegoUIKitPrebuiltLiveAudioRoomController()
                    .seat
                    .getSeatIndexByUserID(a.id);
                final seatB = ZegoUIKitPrebuiltLiveAudioRoomController()
                    .seat
                    .getSeatIndexByUserID(b.id);
                return seatA.compareTo(seatB);
              });
            return ValueListenableBuilder<Map<int, SelectedObject>>(
              valueListenable: GiftUser.userSelected,
              builder: (context, selectedMap, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 325.w,
                      child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.zero,
                        itemCount: sortedUsers.length,
                        itemBuilder: (context, index) {
                          final user = sortedUsers[index];
                          final userId = int.tryParse(user.id) ?? index;
                          final userData =
                              users[userId] ?? const UserInRoomModel();

                          return InkWell(
                            onTap: () {
                              final updatedMap = {...selectedMap};
                              if (updatedMap.containsKey(userId)) {
                                updatedMap.remove(userId);
                              } else {
                                updatedMap[userId] = SelectedObject(
                                  userId: user.id,
                                  name: user.name,
                                  selected: true,
                                );
                              }
                              GiftUser.userSelected.value = updatedMap;
                            },
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      selectedMap.containsKey(userId)
                                          ? ColorManager.primary
                                          : ColorManager.transparent,
                                  radius: 20.w,
                                  child: MainController.streamType.value ==
                                          "audio"
                                      ? CircleAvatar(
                                          radius: 18.w,
                                          child: user.inRoomAttributes
                                                      .value["avatar"] !=
                                                  null
                                              ? ImageViewWidget(
                                                  width: 42.0.w,
                                                  height: 42.0.h,
                                                  url: user.inRoomAttributes
                                                          .value["avatar"] ??
                                                      "",
                                                  boxFit: BoxFit.cover,
                                                  shape: BoxShape.circle,
                                                )
                                              : Text(
                                                  user.name[0],
                                                  style: context.bodyMedium
                                                      .size(20)
                                                      .w600
                                                      .colorExt(
                                                        ColorManager.white,
                                                      ),
                                                ),
                                        )
                                      : CircleAvatar(
                                          radius: 18.w,
                                          child:
                                              userData.image?.isNotEmpty == true
                                                  ? ImageViewWidget(
                                                      width: 42.w,
                                                      height: 42.h,
                                                      url: userData.image ?? "",
                                                      boxFit: BoxFit.cover,
                                                      shape: BoxShape.circle,
                                                    )
                                                  : Text(
                                                      user.name[0],
                                                      style: context.bodyMedium
                                                          .size(20)
                                                          .w600
                                                          .colorExt(
                                                            ColorManager.white,
                                                          ),
                                                    ),
                                        ),
                                ),
                                Positioned(
                                  bottom: 2.h,
                                  right: 0.w,
                                  child: Container(
                                    width: 10.w,
                                    height: 12.h,
                                    decoration: BoxDecoration(
                                      color: ColorManager.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        "${ZegoUIKitPrebuiltLiveAudioRoomController().seat.getSeatIndexByUserID(user.id) + 1}",
                                        style: context.bodyMedium
                                            .size(9)
                                            .w600
                                            .colorExt(ColorManager.white),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        if (GiftUser.userSelected.value.isEmpty) {
                          final newMap = <int, SelectedObject>{};
                          for (final user in sortedUsers) {
                            final userId = int.tryParse(user.id) ?? 0;
                            newMap[userId] = SelectedObject(
                              userId: user.id,
                              name: user.name,
                              selected: true,
                            );
                          }
                          GiftUser.userSelected.value = newMap;
                        } else {
                          GiftUser.userSelected.value = {};
                        }
                      },
                      child: Container(
                        padding: context.paddingSymmetric(
                          horizontal: 15,
                          vertical: 7.0,
                        ),
                        decoration: BoxDecoration(
                          color: ColorManager.primary,
                          borderRadius: 50.radius,
                        ),
                        child: Text(
                          "All",
                          style: context.bodyMedium
                              .colorExt(ColorManager.buttonTextColor),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class SelectedObject extends Equatable {
  final String userId;
  final String name;
  final bool selected;

  const SelectedObject({
    required this.userId,
    required this.name,
    required this.selected,
  });

  @override
  List<Object?> get props => [userId, name, selected];

  SelectedObject copyWith({
    String? userId,
    String? name,
    bool? selected,
  }) {
    return SelectedObject(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      selected: selected ?? this.selected,
    );
  }
}
