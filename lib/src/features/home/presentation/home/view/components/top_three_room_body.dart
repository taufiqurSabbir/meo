import 'package:general/src/core/widgets/country_icon.dart';
import 'package:general/src/core/widgets/reversible_auto_scroll_list_widget.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/home/presentation/home/view/widgets/lock_pk_icon.dart';
import 'package:general/src/features/home/presentation/home/view/widgets/visitors_count.dart';
import '../../../../../../core/index.dart';
import '../../../../../../core/widgets/on_multiable_tab.dart';
import '../../../../domain/entities/room_entity.dart';

class TopThreeRoomBody extends StatelessWidget {
  const TopThreeRoomBody({super.key, required this.rooms});

  final List<RoomEntity> rooms;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
      bloc: di<FetchUserDataBloc>(),
      builder: (context, state) {
        return Container(
          height: ScreenUtil().screenHeight * 0.320,
          padding: context.paddingSymmetric(horizontal: 5),
          child: Row(
            children: [
              if (rooms.isNotEmpty)
                Expanded(
                  child: MultiTapCard(
                    onTap: () {
                      if (state.reqState == RequestState.loaded) {
                        Methods().checkIfRoomHasPassword(
                          context: context,
                          isFomHome: true,
                          roomData: rooms[0],
                        );
                      }
                    },
                    child: Stack(
                      alignment: AlignmentDirectional.center,
                      children: [
                        ImageViewWidget(
                          url: rooms[0].cover ?? '',
                          boxFit: BoxFit.fill,
                          width: ScreenUtil().screenWidth * 0.570,
                          height: ScreenUtil().screenWidth * 0.580,
                        ),
                        Positioned(
                          bottom: 30.h,
                          left: 30.w,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: 1.w,
                                  maxWidth: 100.w,
                                ),
                                child: TextWidget(
                                  rooms[0].name ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.bodyLarge
                                      .colorExt(ColorManager.whiteColor),
                                ),
                              ),
                              5.hBox,
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CountryIcon(
                                    borderRadius: 0.radius,
                                    country: rooms[0].country?.flag ?? '',
                                    countryId: (rooms[0].country?.id ?? '-1')
                                        .toString(),
                                  ),
                                  5.wBox,
                                  if (rooms[0].achievementImages?.isNotEmpty ==
                                      true)
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: 1.0.w,
                                        maxHeight: 20.h,
                                        minHeight: 20.h,
                                        maxWidth: 180.w,
                                      ),
                                      child: ReversibleAutoScrollListWidget(
                                        items: rooms[0].achievementImages ?? [],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: ScreenUtil().screenWidth,
                          width: ScreenUtil().screenWidth,
                          child: ShowSVGA(
                            svgaAssetPath: AssetsManager.grid1,
                            fit: BoxFit.fill,
                          ),
                        ),
                        Positioned(
                          top: 130.h,
                          right: 25.w,
                          child: VisitorsCount(
                            count: rooms[0].visitorsCount.toString(),
                            isTop: true,
                          ),
                        ),
                        Padding(
                          padding: context.paddingOnly(
                            top: 40,
                            end: 28,
                            start: 28,
                          ),
                          child: Align(
                            alignment: Alignment.topRight,
                            child: LockAndPkIcon(
                              isPK: rooms[0].isPK ?? false,
                              passwordStatus: rooms[0].passwordStatus ?? false,
                              hasLuckyBox: rooms[0].hasLuckyBox ?? false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(
                height: ScreenUtil().screenHeight * 0.300,
                width: ScreenUtil().screenWidth * 0.33,
                child: Column(
                  children: [
                    if (rooms.length > 1)
                      Expanded(
                        child: MultiTapCard(
                          onTap: () {
                            if (state.reqState == RequestState.loaded) {
                              Methods().checkIfRoomHasPassword(
                                context: context,
                                isFomHome: true,
                                roomData: rooms[1],
                              );
                            }
                          },
                          child: Stack(
                            alignment: AlignmentDirectional.center,
                            children: [
                              ImageViewWidget(
                                url: rooms[1].cover ?? '',
                                boxFit: BoxFit.fill,
                                width: ScreenUtil().screenWidth * 0.30,
                                height: ScreenUtil().screenWidth * 0.28,
                              ),
                              Padding(
                                padding: context.paddingOnly(
                                  top: 20,
                                  end: 17,
                                  start: 17,
                                ),
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: LockAndPkIcon(
                                    isPK: rooms[1].isPK ?? false,
                                    passwordStatus:
                                        rooms[1].passwordStatus ?? false,
                                    hasLuckyBox: rooms[1].hasLuckyBox ?? false,
                                  ),
                                ),
                              ),
                              PositionedDirectional(
                                bottom: 12.5.h,
                                start: 20.w,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: 1.w,
                                        maxWidth: 100.w,
                                      ),
                                      child: TextWidget(
                                        rooms[1].name ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.bodyLarge
                                            .size(12.5)
                                            .colorExt(ColorManager.whiteColor),
                                      ),
                                    ),
                                    5.hBox,
                                    if (rooms[1]
                                            .achievementImages
                                            ?.isNotEmpty ==
                                        true)
                                      Row(
                                        children: [
                                          CountryIcon(
                                            borderRadius: 0.radius,
                                            country:
                                                rooms[1].country?.flag ?? '',
                                            countryId:
                                                (rooms[1].country?.id ?? '-1')
                                                    .toString(),
                                          ),
                                          5.wBox,
                                          ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minWidth: 1.0.w,
                                              maxHeight: 20.h,
                                              minHeight: 20.h,
                                              maxWidth: 70.w,
                                            ),
                                            child:
                                                ReversibleAutoScrollListWidget(
                                              items:
                                                  rooms[1].achievementImages ??
                                                      [],
                                            ),
                                          ),
                                        ],
                                      ),
                                    2.5.hBox,
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: ScreenUtil().screenWidth,
                                width: ScreenUtil().screenWidth,
                                child: ShowSVGA(
                                  svgaAssetPath: AssetsManager.grid2,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              PositionedDirectional(
                                top: 50.h,
                                end: 8.w,
                                child: VisitorsCount(
                                  count: rooms[1].visitorsCount.toString(),
                                  isTop: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    rooms.length > 2
                        ? Expanded(
                            child: MultiTapCard(
                              onTap: () {
                                if (state.reqState == RequestState.loaded) {
                                  Methods().checkIfRoomHasPassword(
                                    context: context,
                                    isFomHome: true,
                                    roomData: rooms[2],
                                  );
                                }
                              },
                              child: Stack(
                                alignment: AlignmentDirectional.center,
                                children: [
                                  ImageViewWidget(
                                    url: rooms[2].cover ?? '',
                                    boxFit: BoxFit.fill,
                                    width: ScreenUtil().screenWidth * 0.30,
                                    height: ScreenUtil().screenWidth * 0.28,
                                  ),
                                  Padding(
                                    padding: context.paddingOnly(
                                      top: 20,
                                      end: 17,
                                      start: 17,
                                    ),
                                    child: Align(
                                      alignment: Alignment.topRight,
                                      child: LockAndPkIcon(
                                        isPK: rooms[2].isPK ?? false,
                                        passwordStatus:
                                            rooms[2].passwordStatus ?? false,
                                        hasLuckyBox:
                                            rooms[2].hasLuckyBox ?? false,
                                      ),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    bottom: 12.h,
                                    start: 20.w,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ConstrainedBox(
                                          constraints: BoxConstraints(
                                            minWidth: 1.w,
                                            maxWidth: 100.w,
                                          ),
                                          child: TextWidget(
                                            rooms[2].name ?? '',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: context.bodyLarge
                                                .size(12.5)
                                                .colorExt(
                                                    ColorManager.whiteColor),
                                          ),
                                        ),
                                        5.hBox,
                                        if (rooms[2]
                                                .achievementImages
                                                ?.isNotEmpty ==
                                            true)
                                          Row(
                                            children: [
                                              CountryIcon(
                                                borderRadius: 0.radius,
                                                country:
                                                    rooms[2].country?.flag ??
                                                        '',
                                                countryId:
                                                    (rooms[2].country?.id ??
                                                            '-1')
                                                        .toString(),
                                              ),
                                              5.wBox,
                                              ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  minWidth: 1.0.w,
                                                  maxHeight: 20.h,
                                                  minHeight: 20.h,
                                                  maxWidth: 70.w,
                                                ),
                                                child:
                                                    ReversibleAutoScrollListWidget(
                                                  items: rooms[0]
                                                          .achievementImages ??
                                                      [],
                                                ),
                                              ),
                                            ],
                                          ),
                                        2.5.hBox,
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().screenWidth,
                                    width: ScreenUtil().screenWidth,
                                    child: ShowSVGA(
                                      svgaAssetPath: AssetsManager.grid3,
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: 50.h,
                                    end: 8.w,
                                    child: VisitorsCount(
                                      count: rooms[2].visitorsCount.toString(),
                                      isTop: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : 120.hBox,
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
