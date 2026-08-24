import 'dart:ui' as ui;
import 'package:general/src/core/index.dart';
import 'package:general/src/features/moment/presentation/bloc/send_moment_gift_bloc/send_moment_gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';

class GiftBottomBar extends StatefulWidget {
  const GiftBottomBar({
    required this.roomData,
    required this.showData,
    required this.isRoom,
    this.momentId,
    super.key,
  });

  final EnterRoomModel roomData;
  final bool showData;
  final bool isRoom;
  final String? momentId;

  static ValueNotifier<int> numberOfGift = ValueNotifier(1);
  static TypeGift giftType = TypeGift.normal;
  static ValueNotifier<TypeCandy> typeCandy = ValueNotifier(TypeCandy.non);

  @override
  State<GiftBottomBar> createState() => _GiftBottomBarState();
}

class _GiftBottomBarState extends State<GiftBottomBar> {
  @override
  void initState() {
    getUserCoins();
    super.initState();
  }

  @override
  void dispose() {
    GiftUserOnly.userSelected = "";
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LuckyGiftBannerBloc, LuckyGiftBannerState>(
      bloc: di<LuckyGiftBannerBloc>(),
      listener: (context, state) {
        if (state is SendLuckyGiftErrorStateState) {
          Methods.showToast(
            context,
            isError: true,
            message: state.error,
          );
        }
      },
      child: BlocConsumer<SendGiftBloc, SendGiftStates>(
        bloc: di<SendGiftBloc>(),
        builder: (context, state) {
          return Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Padding(
              padding: EdgeInsets.only(bottom: 5.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (widget.showData) ...[
                    const Spacer(flex: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(23.r),
                          child: Image.asset(
                            AssetsManager.coinPayment,
                            scale: 4,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: ValueListenableBuilder<String>(
                            valueListenable: RoomData.instance.myCoins,
                            builder: (context, myCoins, _) {
                              return ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: 10.w,
                                  maxWidth: 100.w,
                                ),
                                child: FittedBox(
                                  child: Text(
                                    myCoins,
                                    style: context.bodyMedium
                                        .colorExt(ColorManager.whiteColor)
                                        .bold,
                                    maxLines: 1,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    7.wBox,
                    ButtonWidget(
                      onPressed: () {
                        context.pushNamedRoute(Routes.coinsPage);
                      },
                      title: Row(
                        children: [
                          TextWidget(
                            StringManager.recharge.tr(),
                            style: context.bodyLarge.bold
                                .colorExt(ColorManager.orange),
                          ),
                          2.wBox,
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 13.h,
                            color: ColorManager.orange,
                          ),
                        ],
                      ),
                      backgroundColor: ColorManager.transparent,
                      isFittedBox: false,
                      paddingButton: context.paddingZero(),
                      titleColor: ColorManager.orange,
                      fontSize: 12.sp,
                      width: 80.w,
                      height: 30.h,
                      radius: 8,
                    ),
                  ],
                  const Spacer(flex: 10),
                  ValueListenableBuilder<TypeCandy>(
                    valueListenable: GiftBottomBar.typeCandy,
                    builder: (BuildContext context, TypeCandy typeCandy, _) {
                      if (typeCandy == TypeCandy.normalCandy) {
                        if (widget.isRoom) {
                          return NormalCandy(
                            sendGift: sendGift,
                            isMoment: false,
                          );
                        } else {
                          return NormalCandy(
                            sendGift: sendMomentGift,
                            isMoment: true,
                          );
                        }
                      } else if (typeCandy == TypeCandy.luckyCandy) {
                        return LuckyCandy(
                          roomData: widget.roomData,
                          showData: widget.showData,
                        );
                      } else {
                        return Container(
                          width: 130.w,
                          height: 35.h,
                          decoration: BoxDecoration(
                            color: ColorManager.transparent,
                            borderRadius: 30.radius,
                            border: Border.all(
                              color: ColorManager.primary,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: InkWell(
                                  onTap: () {
                                    showCustomDialog(
                                      context: context,
                                      widget: sendDialog(context),
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(12.r),
                                        bottomLeft: Radius.circular(12.r),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        ValueListenableBuilder<int>(
                                          valueListenable:
                                              GiftBottomBar.numberOfGift,
                                          builder: (BuildContext context,
                                              int index, _) {
                                            return Text(
                                                GiftBottomBar.numberOfGift.value
                                                    .toString(),
                                                style: context.bodyMedium
                                                    .size(16)
                                                    .colorExt(ColorManager
                                                        .whiteColor));
                                          },
                                        ),
                                        Icon(
                                          Icons.arrow_drop_up,
                                          color: const ui.Color(0xFF2196F3),
                                          size: 23.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: ColorManager.primary,
                                    borderRadius: 30.radius,
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      if (HomePage.isConnectToInternet) {
                                        if (GiftUser
                                            .userSelected.value.isEmpty) {
                                          Methods.showToast(
                                            context,
                                            isError: true,
                                            message: StringManager
                                                .noUsersSelected
                                                .tr(),
                                          );
                                          return;
                                        } else if (GiftScreen.chosenGift ==
                                            null) {
                                          Methods.showToast(
                                            context,
                                            isError: true,
                                            message: StringManager
                                                .noGiftSelected
                                                .tr(),
                                          );
                                          return;
                                        } else if (GiftBottomBar.giftType ==
                                            TypeGift.lucky) {
                                          // 👉 Safe immediate send lucky gift
                                          LuckyGiftController
                                              .instance.numOfRequest = 1;
                                          LuckyCandyState().sendGift(
                                            roomOwnerId:
                                                '${widget.roomData.ownerId}',
                                            context: context,
                                          );
                                          final selectedGiftPrice =
                                              GiftScreen.chosenGift?.price ?? 0;
                                          final numberOfGifts =
                                              GiftBottomBar.numberOfGift.value;
                                          final myCoins = int.tryParse(RoomData
                                                  .instance.myCoins.value) ??
                                              0;
                                          List<String> userSelected = [];
                                          GiftUser.userSelected.value
                                              .forEach((key, value) {
                                            userSelected.add(value.name);
                                          });

                                          if ((selectedGiftPrice *
                                                  numberOfGifts *
                                                  userSelected.length) <=
                                              myCoins) {
                                            GiftBottomBar.typeCandy.value =
                                                TypeCandy.luckyCandy;
                                          } else {
                                            Methods.showToast(
                                              context,
                                              isError: true,
                                              message:
                                                  StringManager.goRecharge.tr(),
                                            );
                                          }
                                        } else {
                                          GiftBottomBar.typeCandy.value =
                                              TypeCandy.normalCandy;
                                        }
                                      } else {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AnimatedDialog(
                                            title:
                                                StringManager.noConnection.tr(),
                                            description: StringManager
                                                .internetConnection
                                                .tr(),
                                            needPopScope: false,
                                            isHideConfirm: true,
                                            cancelText:
                                                StringManager.cancel.tr(),
                                            isUpdateDialog: true,
                                            onTapCancel: () async {
                                              Navigator.pop(context);
                                            },
                                          ),
                                        );
                                      }
                                    },
                                    child: Center(
                                      child: Text(
                                        StringManager.send.tr(),
                                        style: context.bodyMedium.bold.colorExt(
                                            ColorManager.buttonTextColor),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                  ),
                  const Spacer(
                    flex: 1,
                  ),
                ],
              ),
            ),
          );
        },
        listener: (_, state) {
          if (state is SuccessSendGiftStates) {
            GiftBottomBar.numberOfGift.value = 1;
          } else if (state is ErrorSendGiftStates) {
            Methods.showToast(context,
                message: state.error.tr(), isError: true);
            GiftBottomBar.numberOfGift.value = 1;
          } else if (state is LoadingSendGiftStates) {
            Methods.showToast(context, isLoading: true);
          }
        },
      ),
    );
  }

  Widget sendDialog(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .235,
      margin: context.paddingOnly(
        bottom: 45,
        start: 150,
      ),
      width: 100.w,
      decoration: BoxDecoration(
        borderRadius: 5.radius,
        color: ColorManager.greyTabBar,
        border: Border.all(color: ColorManager.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              GiftBottomBar.numberOfGift.value = 1;
              Navigator.pop(context);
            },
            child: Container(
              padding: context.paddingAll(5),
              child: Center(
                  child: Text(
                "1item",
                style: TextStyle(
                    color: GiftBottomBar.numberOfGift.value == 1
                        ? ColorManager.primary
                        : ColorManager.white),
              )),
            ),
          ),
          InkWell(
            onTap: () {
              GiftBottomBar.numberOfGift.value = 5;

              Navigator.pop(context);
            },
            child: Container(
              padding: context.paddingAll(5),
              child: Center(
                  child: Text(
                "5item",
                style: TextStyle(
                    color: GiftBottomBar.numberOfGift.value == 5
                        ? ColorManager.primary
                        : ColorManager.white),
              )),
            ),
          ),
          InkWell(
            onTap: () {
              GiftBottomBar.numberOfGift.value = 9;
              Navigator.pop(context);
            },
            child: Container(
              padding: context.paddingAll(5),
              child: Center(
                  child: Text(
                "9item",
                style: TextStyle(
                    color: GiftBottomBar.numberOfGift.value == 9
                        ? ColorManager.primary
                        : ColorManager.white),
              )),
            ),
          ),
          InkWell(
            onTap: () {
              GiftBottomBar.numberOfGift.value = 99;
              Navigator.pop(context);
            },
            child: Container(
              padding: context.paddingAll(5),
              child: Center(
                  child: Text(
                "99item",
                style: TextStyle(
                    color: GiftBottomBar.numberOfGift.value == 99
                        ? ColorManager.primary
                        : ColorManager.white),
              )),
            ),
          ),
          InkWell(
            onTap: () {
              GiftBottomBar.numberOfGift.value = 999;

              Navigator.pop(context);
            },
            child: Container(
              padding: context.paddingAll(5),
              child: Center(
                  child: Text(
                "999item",
                style: TextStyle(
                    color: GiftBottomBar.numberOfGift.value == 999
                        ? ColorManager.primary
                        : ColorManager.white),
              )),
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                GiftBottomBar.numberOfGift.value = 9999;
              });
              Navigator.pop(context);
            },
            child: Container(
              padding: context.paddingAll(5),
              child: Center(
                  child: Text(
                "9999item",
                style: TextStyle(
                    color: GiftBottomBar.numberOfGift.value == 9999
                        ? ColorManager.primary
                        : ColorManager.white),
              )),
            ),
          ),
        ],
      ),
    );
  }

  void sendGift(int? compoNum) {
    final selectedGiftPrice = GiftScreen.chosenGift?.price ?? 0;
    final numberOfGifts = GiftBottomBar.numberOfGift.value;
    final myCoins = int.tryParse(RoomData.instance.myCoins.value) ?? 0;
    List<String> userSelected = [];
    List<String> userSelectedName = [];

    GiftUser.userSelected.value.forEach((key, value) {
      userSelected.add(value.userId);
    });
    GiftUser.userSelected.value.forEach((key, value) {
      userSelectedName.add(value.name);
    });
    String toUid = "";
    for (int i = 0; i < userSelected.length; i++) {
      toUid += '${userSelected[i].toString()},';
    }

    if (((selectedGiftPrice * numberOfGifts * userSelected.length) <=
            myCoins) ||
        (GiftBottomBar.giftType == TypeGift.bag)) {
      (userSelected.isEmpty && GiftUserOnly.userSelected == "")
          ? di<SendGiftBloc>().add(
              SendGiftesEvent(
                roomId: widget.roomData.id.toString(),
                id: di<GiftBloc>().state.giftId.toString(),
                toUid: "",
                num: GiftBottomBar.numberOfGift.value.toString(),
                userSelected: userSelected,
                userSelectedName: userSelectedName,
                myCoins: myCoins,
                selectedGiftPrice: selectedGiftPrice,
                numberOfGifts: numberOfGifts,
                giftData: GiftScreen.chosenGift,
                typeGift: GiftBottomBar.giftType.name,
                toZego: false,
              ),
            )
          : compoNum != null
              ? di<SendGiftBloc>().add(
                  SendGiftesEvent(
                    roomId: widget.roomData.id.toString(),
                    id: di<GiftBloc>().state.giftId.toString(),
                    toUid: GiftUserOnly.userSelected == ""
                        ? toUid.substring(0, toUid.length - 1)
                        : GiftUserOnly.userSelected,
                    num: (compoNum * GiftBottomBar.numberOfGift.value)
                        .toString(),
                    userSelected: userSelected,
                    userSelectedName: userSelectedName,
                    myCoins: myCoins,
                    selectedGiftPrice: selectedGiftPrice,
                    numberOfGifts: numberOfGifts,
                    typeGift: GiftBottomBar.giftType.name,
                    giftData: GiftScreen.chosenGift,
                    toZego: false,
                  ),
                )
              : di<SendGiftBloc>().add(
                  SendGiftesEvent(
                    roomId: widget.roomData.id.toString(),
                    id: di<GiftBloc>().state.giftId.toString(),
                    toUid: GiftUserOnly.userSelected == ""
                        ? toUid.substring(0, toUid.length - 1)
                        : GiftUserOnly.userSelected,
                    num: GiftBottomBar.numberOfGift.value.toString(),
                    userSelected: userSelected,
                    userSelectedName: userSelectedName,
                    myCoins: myCoins,
                    selectedGiftPrice: selectedGiftPrice,
                    numberOfGifts: numberOfGifts,
                    toZego: false,
                    giftData: GiftScreen.chosenGift,
                    typeGift: GiftBottomBar.giftType.name,
                  ),
                );
    } else {
      Methods.showToast(
        context,
        isError: true,
        message: StringManager.goRecharge.tr(),
      );
    }
  }

  void sendMomentGift(int? compoNum) {
    final selectedGiftPrice = GiftScreen.chosenGift?.price ?? 0;
    final numberOfGifts = GiftBottomBar.numberOfGift.value;
    final myCoins = int.tryParse(RoomData.instance.myCoins.value) ?? 0;

    if ((selectedGiftPrice * numberOfGifts * 1) <= myCoins) {
      if (GiftScreen.chosenGift!.giftType == "alpha") {
        di<AlphaGiftManagerBloc>().add(ShowAlphaGift(
          imgFile: GiftScreen.chosenGift?.showImg ?? "",
          isFamousGift: false,
        ));
      }

      di<GiftBloc>().add(ShowGiftsEvent(
        pathGift: GiftScreen.chosenGift?.showImg ?? "",
        isShowGift: true,
        isFamousGift: false,
        giftType: GiftScreen.chosenGift!.giftType == "svga"
            ? ShowGiftType.svga
            : GiftScreen.chosenGift!.giftType == "mp4"
                ? ShowGiftType.mp4
                : GiftScreen.chosenGift!.giftType == "alpha"
                    ? ShowGiftType.alpha
                    : ShowGiftType.vap,
      ));

      di<SendMomentGiftBloc>().add(SendGiftsEvent(
        momentID: widget.momentId ?? "",
        giftId: di<GiftBloc>().state.giftId.toString(),
        number: numberOfGifts.toString(),
      ));
    } else {
      Methods.showToast(
        context,
        isError: true,
        message: StringManager.goRecharge.tr(),
      );
    }
  }
}
