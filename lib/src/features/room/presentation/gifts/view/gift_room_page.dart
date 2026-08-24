import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';
import 'package:general/src/features/room/data/model/enter_room_model.dart';
import 'package:general/src/features/room/domain/entities/gifts_entity.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

class GiftScreen extends StatefulWidget {
  final MyDataModel myDataModel;
  final EnterRoomModel roomData;
  final List<ZegoUIKitUser>? users;
  final bool isSingleUser;
  final bool isRoom;
  final String? userId;
  final String? userImage;
  final String? userName;
  final String? momentId;

  const GiftScreen({
    required this.myDataModel,
    required this.users,
    required this.roomData,
    required this.isSingleUser,
    required this.isRoom,
    required this.userId,
    required this.userImage,
    required this.userName,
    this.momentId,
    super.key,
  });

  static GiftsEntity? chosenGift;

  @override
  State<GiftScreen> createState() => _GiftScreenState();
}

class _GiftScreenState extends State<GiftScreen> with TickerProviderStateMixin {
  late final TabController? giftController;

  @override
  void initState() {
    super.initState();
    GiftBottomBar.numberOfGift.value = 1;
    if (widget.isRoom == false) {
      GiftUser.userSelected.value.clear();
      GiftUserOnly.userSelected = widget.userId ?? "";
      GiftUser.userSelected.value.putIfAbsent(
        0,
        () => SelectedObject(
          userId: widget.userId ?? "",
          selected: true,
          name: widget.userName ?? "",
        ),
      );
      if (di<FetchGiftBloc>().state.appReqState != RequestState.loaded) {
        di<FetchGiftBloc>().add(const FetchAppGiftEvent(type: 1));
      }
    }
    giftController = TabController(length: widget.isRoom ? 8 : 7, vsync: this);

    GiftBottomBar.giftType = TypeGift.normal;
    GiftScreen.chosenGift = null;

    giftController?.addListener(() {
      if (widget.isRoom) {
        switch (giftController?.index) {
          case 0:
            GiftBottomBar.giftType = TypeGift.normal;
            break;
          case 1:
            GiftBottomBar.giftType = TypeGift.event;
            if (di<FetchGiftBloc>().state.eventReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchEventGiftEvent(type: 7));
            }
            break;
          case 2:
            GiftBottomBar.giftType = TypeGift.lucky;
            if (di<FetchGiftBloc>().state.luckyReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchLuckyGiftEvent(type: 6));
            }
            break;
          case 3:
            GiftBottomBar.giftType = TypeGift.spical;
            if (di<FetchGiftBloc>().state.specialReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchSpecialGiftEvent(type: 2));
            }
            break;
          case 4:
            GiftBottomBar.giftType = TypeGift.famous;
            if (di<FetchGiftBloc>().state.famousReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchFamousGiftEvent(type: 5));
            }
            break;
          case 5:
            GiftBottomBar.giftType = TypeGift.country;
            if (di<FetchGiftBloc>().state.countryReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchCountryGiftEvent(type: 3));
            }
            break;
          case 6:
            GiftBottomBar.giftType = TypeGift.vip;
            if (di<FetchGiftBloc>().state.vipReqState != RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchVipGiftEvent(type: 9));
            }
            break;
          case 7:
            GiftBottomBar.giftType = TypeGift.bag;
            di<FetchGiftBloc>().add(const FetchBagGiftEvent());
            break;
        }
      } else {
        switch (giftController?.index) {
          case 0:
            GiftBottomBar.giftType = TypeGift.normal;
            break;
          case 1:
            GiftBottomBar.giftType = TypeGift.event;
            if (di<FetchGiftBloc>().state.eventReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchEventGiftEvent(type: 7));
            }
            break;
          case 2:
            GiftBottomBar.giftType = TypeGift.spical;
            if (di<FetchGiftBloc>().state.specialReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchSpecialGiftEvent(type: 2));
            }
            break;
          case 3:
            GiftBottomBar.giftType = TypeGift.famous;
            if (di<FetchGiftBloc>().state.famousReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchFamousGiftEvent(type: 5));
            }
            break;
          case 4:
            GiftBottomBar.giftType = TypeGift.country;
            if (di<FetchGiftBloc>().state.countryReqState !=
                RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchCountryGiftEvent(type: 3));
            }
            break;
          case 5:
            GiftBottomBar.giftType = TypeGift.vip;
            if (di<FetchGiftBloc>().state.vipReqState != RequestState.loaded) {
              di<FetchGiftBloc>().add(const FetchVipGiftEvent(type: 9));
            }
            break;
          case 6:
            GiftBottomBar.giftType = TypeGift.bag;
            di<FetchGiftBloc>().add(const FetchBagGiftEvent());
            break;
        }
      }
    });
  }

  @override
  void dispose() {
    GiftScreen.chosenGift = null;
    di<GiftBloc>().add(
      const ChangeGiftDataEvent(numOfGift: -1, giftId: -1, giftPrice: -1),
    );

    super.dispose();
  }

  double precentage = MyDataModel.getInstance().level?.senderPer ?? 0;
  num remSenderLevel = MyDataModel.getInstance().level?.remSenderLevel ?? 0;
  int nextSenderLevel = MyDataModel.getInstance().level?.nextSenderLevel ?? 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FetchGiftBloc, FetchGiftsStates>(
      bloc: di<FetchGiftBloc>(),
      builder: (context, state) {
        return ValueListenableBuilder<TypeCandy>(
          valueListenable: GiftBottomBar.typeCandy,
          builder: (BuildContext context, TypeCandy typeCabdy, _) {
            if (typeCabdy == TypeCandy.luckyCandy) {
              return SizedBox(
                height: MediaQuery.of(context).size.height / 9,
                child: GiftBottomBar(
                  roomData: widget.roomData,
                  isRoom: widget.isRoom,
                  showData: false,
                ),
              );
            } else {
              return Container(
                height: MediaQuery.of(context).size.height / 2.4,
                width: double.infinity,
                padding: context.paddingAll(5),
                decoration: const BoxDecoration(
                  color: ColorManager.black,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.isRoom)
                      widget.isSingleUser
                          ? GiftUserOnly(
                              userId: widget.userId ?? "",
                              ownerId: widget.roomData.ownerId.toString(),
                              userImage: widget.userImage ?? "",
                              userName: widget.userName ?? "",
                            )
                          : GiftUser(
                              users: widget.users ?? [],
                              ownerId: widget.roomData.ownerId.toString(),
                            ),
                    5.hBox,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: TabBar(
                        tabAlignment: TabAlignment.start,
                        isScrollable: true,
                        dividerHeight: 0,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: MDIndicator(
                          indicatorColor: ColorManager.white,
                          indicatorWidth: 17.0.w,
                          indicatorHeight: 4.h,
                          radius: 20,
                        ),
                        labelStyle: context.bodyMedium
                            .colorExt(ColorManager.whiteColor),
                        unselectedLabelStyle: context.bodyMedium.colorExt(
                            ColorManager.white.withValues(alpha: (0.6))),
                        controller: giftController,
                        padding: EdgeInsets.zero,
                        labelPadding: context.paddingSymmetric(
                            vertical: 5, horizontal: 10),
                        automaticIndicatorColorAdjustment: false,
                        tabs: [
                          Text(
                            StringManager.appGift.tr(),
                          ),
                          Text(
                            StringManager.eventGift.tr(),
                          ),
                          if (widget.isRoom)
                            Text(
                              StringManager.luckyGifts.tr(),
                            ),
                          Text(
                            StringManager.spicalGift.tr(),
                          ),
                          Text(
                            StringManager.famousGifts.tr(),
                          ),
                          Text(
                            StringManager.country.tr(),
                          ),
                          Text(
                            StringManager.vipGift.tr(),
                          ),
                          Text(
                            StringManager.bagGift.tr(),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: giftController,
                        children: [
                          PageViewGiftWidget(
                            giftType: TypeGift.normal,
                            data: state.appGifts,
                            state: state.appReqState,
                            message: state.appMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                          PageViewGiftWidget(
                            giftType: TypeGift.event,
                            data: state.eventGifts,
                            state: state.eventReqState,
                            message: state.eventMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                          if (widget.isRoom)
                            PageViewGiftWidget(
                              giftType: TypeGift.lucky,
                              data: state.luckyGifts,
                              state: state.luckyReqState,
                              message: state.luckyMessage,
                              userCoins: widget.myDataModel.myStore?.coins
                                      .toString() ??
                                  '',
                              myData: widget.myDataModel,
                            ),
                          PageViewGiftWidget(
                            giftType: TypeGift.spical,
                            data: state.specialGifts,
                            state: state.specialReqState,
                            message: state.specialMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                          PageViewGiftWidget(
                            giftType: TypeGift.famous,
                            data: state.famousGifts,
                            state: state.famousReqState,
                            message: state.famousMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                          PageViewGiftWidget(
                            giftType: TypeGift.country,
                            data: state.countryGifts,
                            state: state.countryReqState,
                            message: state.countryMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                          PageViewGiftWidget(
                            giftType: TypeGift.vip,
                            data: state.vipGifts,
                            state: state.vipReqState,
                            message: state.vipMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                          PageViewGiftWidget(
                            giftType: TypeGift.bag,
                            data: state.bagGifts,
                            state: state.bagReqState,
                            message: state.bagMessage,
                            userCoins:
                                widget.myDataModel.myStore?.coins.toString() ??
                                    '',
                            myData: widget.myDataModel,
                          ),
                        ],
                      ),
                    ),
                    GiftBottomBar(
                      showData: true,
                      roomData: widget.roomData,
                      isRoom: widget.isRoom,
                      momentId: widget.momentId ?? "",
                    ),
                  ],
                ),
              );
            }
          },
        );
      },
    );
  }
}
