part of 'package:general/src/features/home/presentation/home/view/home_page.dart';

class _TabBarBody extends StatelessWidget {
  const _TabBarBody({required this.controller});

  final TabController controller;

  Future<void> enterRoom(BuildContext context, MyRoom? data) async {
    if (HomePage.isConnectToInternet) {
      if (MyDataModel.getInstance().hasRoom ?? false) {
        Future.delayed(
          const Duration(milliseconds: 700),
          () {
            Methods().enterRoom(
              context: context,
              roomData: RoomEntity(
                ownerId: MyDataModel.getInstance().id,
                id: data?.id,
                name: data?.name,
                cover: data?.cover,
                roomBackground: data?.roomBackground,
                mode: data?.mode.toString(),
                uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
                giftPrice: data?.giftPrice,
                ownerSpecialId: MyDataModel.getInstance().specialIdImage,
                ownerImageColor: MyDataModel.getInstance().imageColorEntity,
              ),
              isLocked: false,
              isLive: false,
            );
          },
        );
      } else {
        context.pushNamedRoute(Routes.createRoomPage);
      }
    } else {
      Methods.showToast(
        context,
        isError: true,
        message: StringManager.unableToConnect.tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      bloc: di<HomeBloc>(),
      builder: (context, state) {
        if (controller.index != state.currentIndex) {
          controller.animateTo(state.currentIndex);
        }
        return Row(
          children: [
            5.wBox,
            Expanded(
              child: TabBar(
                controller: controller,
                overlayColor: WidgetStateColor.transparent,
                indicatorSize: TabBarIndicatorSize.label,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerHeight: 0,
                indicator: MDIndicator(
                  indicatorColor: ColorManager.headerColor,
                  indicatorWidth: 17.0.w,
                  indicatorHeight: 4.h,
                  radius: 20,
                ),
                labelPadding: context.paddingOnly(end: 10),
                unselectedLabelStyle: context.bodyLarge.w500
                    .colorExt(ColorManager.headerColor.withValues(alpha: (0.5)))
                    .size(18),
                labelStyle: context.bodyLarge.w600
                    .colorExt(ColorManager.headerColor)
                    .size(18),
                tabs: [
                  Text(StringManager.me.tr()),
                  Text(StringManager.popular.tr()),
                  if (ConstantsManager.isShowLive)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Text(StringManager.live.tr()),
                        Positioned(
                          top: -5,
                          right: -10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "New",
                              style: context.bodySmall.w600
                                  .colorExt(Colors.white)
                                  .size(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  Text(StringManager.discover.tr()),
                ],
              ),
            ),
            BlocBuilder<FetchMyRoomDataBloc, FetchMyRoomDataState>(
              bloc: di<FetchMyRoomDataBloc>(),
              builder: (context, state) {
                return state.requestState == RequestState.loaded
                    ? MultiTapCard(
                        onTap: () {
                          if (ConstantsManager.isShowLive) {
                            if (RoomData.instance.inRoom) {
                              Methods().exitFromRoom(
                                RoomData.instance.room.ownerId.toString(),
                                RoomData.instance.room.id!,
                                navKey.currentState!.context,
                                callback: () async {
                                  context.pushNamedRoute(Routes.startLive,
                                      arguments: state.rooms);
                                },
                              );
                            } else {
                              if (controller.index == 2) {
                                ZegoExpressEngine.instance
                                    .logoutRoom(MyDataModel.getInstance()
                                        .id!
                                        .toString())
                                    .then((c) {
                                  context.pushNamedRoute(Routes.startLive,
                                      arguments: state.rooms);
                                }).onError((err, x) {
                                  context.pushNamedRoute(Routes.startLive,
                                      arguments: state.rooms);
                                });
                              } else {
                                context.pushNamedRoute(Routes.startLive,
                                    arguments: state.rooms);
                              }
                            }
                          } else {
                            enterRoom(context, state.rooms?.audio);
                          }
                        },
                        child: Image.asset(
                          AssetsManager.icon1,
                          height: 24.5.h,
                          width: 24.5.w,
                          color: ColorManager.headerColor,
                        ),
                      )
                    : const SizedBox();
              },
            ),
            IconButton(
              onPressed: () {
                // showDialog(
                //   context: context,
                //   barrierDismissible:!(state.config?.isForce ?? false),
                //   barrierColor: Colors.black.withOpacity(0.5), // <-- IMPORTANT
                //
                //   builder: (_) => PopScope(
                //     canPop: false,
                //     onPopInvoked: (_) {}, // block back press
                //
                //     child: ForceUpdateDialog(
                //       description: StringManager.updatDesc.tr(),
                //       isOptionalUpdate:!(state.config?.isForce ?? false),
                //       onConfirm: () {
                //         Methods.openUrl(
                //           "https://play.google.com/store/apps/details?id=com.eagle.chat.app",
                //         );
                //       },
                //     ),
                //   ),
                // );
               Navigator.pushNamed(context, Routes.searchScreen);
              },
              icon: Image.asset(
                AssetsManager.searchIcon,
                height: 27.5.h,
                width: 27.5.w,
                color: ColorManager.headerColor,
              ),
            ),
          ],
        );
      },
    );
  }
}
