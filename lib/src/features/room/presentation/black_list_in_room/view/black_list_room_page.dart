import 'package:flutter/cupertino.dart';
import 'package:general/src/features/room/presentation/black_list_in_room/bloc/black_list_room_bloc.dart';
import '../../../../../core/index.dart';
import '../../../../../core/widgets/level_container.dart';
import '../../../../../core/widgets/male_female_icon.dart';
import '../../../../../core/widgets/vip_container.dart';

class BlockListRoomPage extends StatefulWidget {
  final String roomId;

  const BlockListRoomPage({
    required this.roomId,
    super.key,
  });

  @override
  State<BlockListRoomPage> createState() => _BlockListRoomPageState();
}

class _BlockListRoomPageState extends State<BlockListRoomPage> {
  @override
  void initState() {
    di<BlockListRoomBloc>().add(GetUsersBlockListEvent(roomId: widget.roomId));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BlockListRoomBloc, BlockListRoomStates>(
      bloc: di<BlockListRoomBloc>(),
      listener: (context, state) {
        if (state.removeUserReqState.isError) {
          Methods.showToast(context, message: state.removeUserMsg);
        } else if (state.removeUserReqState.isLoading) {
          Methods.showToast(context, isLoading: true);
        }
      },
      child: Scaffold(
        appBar: AppBarWidget(
          backgroundColor: ColorManager.white,
          title: StringManager.blockList,
          titleStyle: context.bodyLarge.bold,
        ),
        body: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          width: MediaQuery.sizeOf(context).width,
          child: Padding(
            padding: context.paddingAll(15),
            child: Column(
              children: [
                BlocBuilder<BlockListRoomBloc, BlockListRoomStates>(
                  bloc: di<BlockListRoomBloc>(),
                  builder: (context, state) {
                    return RefreshIndicatorWidget(
                      onRefresh: () async {
                        di<BlockListRoomBloc>()
                            .add(GetUsersBlockListEvent(roomId: widget.roomId));
                      },
                      child: HandlingDataWidget(
                        reqState: state.reqState,
                        title: StringManager.titleBlockList.tr(),
                        subTitle: StringManager.subTitleBlockList.tr(),
                        titleStyle: context.bodyLarge
                            .colorExt(ColorManager.greyTextColor),
                        onTap: () => di<BlockListRoomBloc>()
                            .add(GetUsersBlockListEvent(roomId: widget.roomId)),
                        child: ListView.builder(
                          itemCount: state.users.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: context.paddingSymmetric(vertical: 5.h),
                              child: Padding(
                                padding: context.paddingAll(10),
                                child: Row(
                                  children: [
                                    UserImage(
                                      image:
                                          state.users[index].profile?.image ??
                                              "",
                                      imageSize: 45.sp,
                                    ),
                                    10.wBox,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            TextWidget(
                                              state.users[index].name
                                                  .toString(),
                                              style: context.bodyLarge.w600,
                                            ),
                                            5.wBox,
                                            MaleFemaleIcon(
                                              maleOrFeamle:
                                                  MyDataModel.getInstance()
                                                      .profile
                                                      ?.gender,
                                              age: MyDataModel.getInstance()
                                                  .profile
                                                  ?.age,
                                            ),
                                          ],
                                        ),
                                        5.hBox,
                                        Row(
                                          children: [
                                            if (MyDataModel.getInstance()
                                                    .vip1
                                                    ?.img1 ==
                                                "")
                                              VipContainer(
                                                vip: MyDataModel.getInstance()
                                                        .vip1
                                                        ?.img1 ??
                                                    "",
                                                width: 35.w,
                                                height: 18.h,
                                              ),
                                            Row(
                                              children: [
                                                5.wBox,
                                                LevelContainer(
                                                  width: 30.w,
                                                  height: 15.h,
                                                  image:
                                                      MyDataModel.getInstance()
                                                              .level
                                                              ?.senderImage ??
                                                          "",
                                                ),
                                                5.wBox,
                                                LevelContainer(
                                                  width: 30.w,
                                                  height: 15.h,
                                                  image:
                                                      MyDataModel.getInstance()
                                                              .level
                                                              ?.receiverImage ??
                                                          "",
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: () {
                                        di<BlockListRoomBloc>().add(
                                          RemoveUsersBlockListEvent(
                                            roomId: widget.roomId,
                                            userId: state.users[index].id
                                                    ?.toString() ??
                                                "",
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        CupertinoIcons.delete,
                                        color: ColorManager.redAccount,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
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
      ),
    );
  }
}
