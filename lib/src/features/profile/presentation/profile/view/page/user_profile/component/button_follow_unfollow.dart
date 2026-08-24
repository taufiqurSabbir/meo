part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

// ignore: must_be_immutable
class ButtonFollowUnfollow extends StatefulWidget {
  final UserEntity? userEntity;
  const ButtonFollowUnfollow({
    super.key,
    required this.userEntity,
  });

  @override
  State<ButtonFollowUnfollow> createState() => _ButtonFollowUnfollowState();
}

class _ButtonFollowUnfollowState extends State<ButtonFollowUnfollow> {
  bool isFollow = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    isFollow = widget.userEntity?.isFollow ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.white,
        gradient: LinearGradient(colors: [
          ColorManager.white,
          ColorManager.white.withOpacity(0.2),
        ]),
        boxShadow: const [
          BoxShadow(
            color: ColorManager.white,
            blurRadius: 50,
            spreadRadius: 60,
            offset: Offset(3, 3),
          ),
        ],
      ),
      padding: context.paddingSymmetric(horizontal: 20, vertical: 10),
      height: 70.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BottomNavItem(
            label: StringManager.sayHi.tr(),
            color: ColorManager.orange3,
            icon: ImageWidget(
              height: 18,
              width: 20,
              boxFit: BoxFit.fill,
              image: AssetsManager.profileMessageIcon,
              color: ColorManager.buttonTextColor,
            ),
            onTap: () {
              final user = widget.userEntity;
              if (user?.isFriend ?? false) {
                di<FetchUsersChatBloc>().add(UpdateTotalMessages(
                    userId: user?.id.toString(), isIncreased: false));
                Navigator.pushNamed(
                  context,
                  Routes.messages,
                  arguments: MessagesParameter(
                    hasColorName: false,
                    name: user?.name ?? '',
                    image: user?.profile?.image ?? '',
                    userId: '${user?.id ?? 0}',
                  ),
                );
              } else {
                di<FetchUsersChatBloc>().add(UpdateTotalMessages(
                    userId: user?.id.toString(), isIncreased: false));
                Navigator.pushNamed(
                  context,
                  Routes.messages,
                  arguments: MessagesParameter(
                    hasColorName: false,
                    isNotFriend: true,
                    name: user?.name ?? '',
                    image: user?.profile?.image ?? '',
                    userId: '${user?.id ?? 0}',
                  ),
                );
              }
            },
          ),
          20.wBox,
          BlocConsumer<FollowBloc, FollowState>(
            bloc: di<FollowBloc>(),
            listener: (context, state) {
              if (state is FollowSuccessState || state is UnFollowSuccessState) {
                setState(() {
                  isFollow = !isFollow;
                  isLoading = false;
                });
              }
            },
            builder: (context, state) {
              return BottomNavItem(
                isLoading: isLoading,
                icon: Icon(
                  isFollow ? Icons.favorite : Icons.favorite_border_outlined,
                  size: 20,
                  color: ColorManager.white,
                ),
                color: ColorManager.primary,
                label: isFollow
                    ? StringManager.unFollow.tr()
                    : (widget.userEntity?.isFollowingMe == true)
                    ? StringManager.followBack.tr()
                    : StringManager.follow.tr(),
                onTap: () {
                  if (isFollow) {
                    showDialog(
                      context: context,
                      builder: (_) => AnimatedDialog(
                        cancelText: StringManager.no.tr(),
                        description: StringManager.sureUnFollow2.tr(),
                        titleDivider: false,
                        conText: StringManager.yes.tr(),
                        color: ColorManager.primary,
                        onTap: () {
                          Navigator.of(context).pop();
                          setState(() => isLoading = true);
                          di<FollowBloc>().add(
                            UnFollowEvent(
                              userId: '${widget.userEntity?.id ?? 0}',
                              relationType: RelationType.profile,
                            ),
                          );
                        },
                      ),
                    );
                  } else {
                    setState(() => isLoading = true);
                    di<FollowBloc>().add(
                      FollowEvent(
                        userEntity: widget.userEntity!,
                        relationType: RelationType.profile,
                      ),
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class BottomNavItem extends StatelessWidget {
  const BottomNavItem({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final Widget icon;
  final Color color;
  final void Function() onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: context.paddingSymmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: 20.radius,
        ),
        child: InkWell(
          onTap: isLoading ? null : onTap,
          child: isLoading?SizedBox(
            height: 16.h,
            width: 10.w,
            child: const LoadingWidget()
          ): Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              1.wBox,
              TextWidget(
                label,
                style: context.bodyMedium
                    .size(14)
                    .colorExt(ColorManager.whiteColor),
              ),
            ],
            ),
        ),
      ),
    );
  }
}

   /*  Container(
            width: ScreenUtil().screenWidth,
            color: ColorManager.magnolia,
            child: Padding(
              padding: context.paddingSymmetric(horizontal: 15, vertical: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (userEntity!.nowRoom!.id != null)
                    Expanded(
                      child: ButtonWidget(
                        radius: 8.r,
                        padding: EdgeInsets.zero,
                        paddingButton: EdgeInsets.zero,
                        height: 52.h,
                        backgroundColor: ColorManager.testBottomColor,
                        title: TextWidget(
                          StringManager.findMe.tr(),
                          style: context.bodyMedium
                              .copyWith(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w500,
                              )
                              .colorExt(ColorManager.white),
                        ),
                        onPressed: () {
                          Methods().checkIfRoomHasPassword(
                            context: context,
                            roomData: RoomEntity(
                              ownerId: userEntity?.id,
                              id: userEntity?.nowRoom?.id,
                              roomName: userEntity?.nowRoom?.roomName,
                              cover: userEntity?.nowRoom?.roomCover,
                              roomBackground: userEntity?.nowRoom?.roomBackground,
                              mode: userEntity?.nowRoom?.mode,
                              giftPrice: userEntity?.nowRoom?.giftPrice,
                            ),
                          );
                        },
                      ),
                    ),
                  10.wBox,
                  BlocConsumer<FollowBloc, FollowState>(
                    bloc: di<FollowBloc>(),
                    listener: (context, __) {
                      if (__ is UnFollowSuccessState) {
                        isFollow = !isFollow;
                      }
                      if (__ is FollowSuccessState) {
                        isFollow = !isFollow;
                      }
                    },
                    builder: (context, __) {
                      return Expanded(
                        child: ButtonWidget(
                          radius: 8.r,
                          paddingButton: EdgeInsets.zero,
                          backgroundColor: ColorManager.primary,
                          height: 52.h,
                          onPressed: () {
                            if (isFollow) {
                              di<FollowBloc>().add(
                                UnFollowEvent(
                                  userId: '${userEntity?.id ?? 0}',
                                  fType: RelationType.profile,
                                ),
                              );
                            } else {
                              di<FollowBloc>().add(
                                FollowEvent(
                                  userEntity: userEntity!,
                                  relationType: RelationType.profile,
                                ),
                              );
                            }
                          },
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add,
                                color: Colors.white,
                              ),
                              TextWidget(
                                (isFollow)
                                    ? StringManager.unFollow.tr()
                                    : StringManager.follow.tr(),
                                style: context.bodyMedium
                                    .copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w500,
                                    )
                                    .colorExt(ColorManager.white),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  10.wBox,
                  Expanded(
                    child: ButtonWidget(
                      height: 52.h,
                      radius: 8.r,
                      backgroundColor: ColorManager.testBottomColor,
                      paddingButton: EdgeInsets.zero,
                      onPressed: () {
                         if (userEntity?.isFriend ?? false) {
                        di<FetchUsersChatBloc>().add(
                          UpdateTotalMessages(
                            userId: userEntity?.id.toString(),
                            isIncreased: false,
                          ),
                        );
                        Navigator.pushNamed(
                          context,
                          Routes.messages,
                          arguments: MessagesParameter(
                            hasColorName: false,
                            name: userEntity?.name ?? '',
                            image: userEntity?.profile?.image ?? '',
                            userId: '${userEntity?.id ?? 0}',
                          ),
                        );
                        } else {
                           di<FetchUsersChatBloc>().add(
                             UpdateTotalMessages(
                               userId: userEntity?.id.toString(),
                               isIncreased: false,
                             ),
                           );
                           Navigator.pushNamed(
                             context,
                             Routes.messages,
                             arguments: MessagesParameter(
                               hasColorName: false,
                               name: userEntity?.name ?? '',
                               image: userEntity?.profile?.image ?? '',
                               userId: '${userEntity?.id ?? 0}',
                               isNotFriend: true,
                             ),
                           );
                        }
                      },
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            AssetsManager.chatWithUser,
                            height: 20.h,
                            width: 20.w,
                          ),
                          5.wBox,
                          TextWidget(
                            StringManager.chat.tr(),
                            style: context.bodyMedium
                                .copyWith(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                )
                                .colorExt(ColorManager.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),*/

/* Expanded(
            child: ButtonWidget(
              backgroundColor: ColorManager.transparent,
              borderColor: ColorManager.primary,
              onPressed: () {
                if (userEntity?.isFriend ?? false) {
                  di<FetchUsersChatBloc>().add( UpdateTotalMessages(userId: userEntity?.id.toString(),isIncreased: false));
                  Navigator.pushNamed(
                    context,
                    Routes.messages,
                    arguments: MessagesParameter(
                      hasColorName: false,
                      name: userEntity?.name ?? '',
                      image: userEntity?.profile?.image ?? '',
                      userId: '${userEntity?.id ?? 0}',
                    ),
                  );
                } else {
                  Methods.showToast(context,
                      message: StringManager.youAreNotFriends.tr(),
                      isError: true);
                }
              },
              title: Row(
                children: [
                  Image.asset(
                    AssetsManager.chatIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                  5.wBox,
                  TextWidget(
                    StringManager.chat.tr(),
                    style: context.bodyMedium.w600
                        .colorExt(ColorManager.primary),
                  ),
                ],
              ),
              fontSize: 12,
              height: 40.h,
            ),
          ),*/
/* ButtonWidget(
            onPressed: () {
              if (isFollow) {
                di<FollowBloc>().add(
                  UnFollowEvent(
                    userId: '${userEntity?.id ?? 0}',
                    fType: RelationType.profile,
                  ),
                );
              } else {
                di<FollowBloc>().add(
                  FollowEvent(
                    userEntity: userEntity!,
                    relationType: RelationType.profile,
                  ),
                );
              }
            },
            title: Row(
              children: [
                Image.asset(
                  AssetsManager.followIcon,
                  height: 24.h,
                  width: 24.w,
                ),
                5.wBox,
                TextWidget(
                  (isFollow)
                      ? StringManager.unFollow.tr()
                      : StringManager.follow.tr(),
                  style: context.bodyMedium.w600,
                ),
              ],
            ),
            height: 40.h,
          ),*/
/* Expanded(
            child: ButtonWidget(
              backgroundColor: ColorManager.transparent,
              borderColor: ColorManager.primary,
              titleColor: ColorManager.primary,
              onPressed: () {

                Methods().checkIfRoomHasPassword(context: context, roomData: RoomEntity(
                  ownerId: userEntity?.id,
                  id: userEntity?.nowRoom?.id,
                  roomName: userEntity?.nowRoom?.roomName,
                  cover: userEntity?.nowRoom?.roomCover,
                  roomBackground: userEntity?.nowRoom?.roomBackground,
                  mode: userEntity?.nowRoom?.mode,
                  giftPrice: userEntity?.nowRoom?.giftPrice,
                ),
                );
              },
              title: StringManager.findMe.tr(),
              fontSize: 14,
              height: 40.h,
            ),
          ),*/
