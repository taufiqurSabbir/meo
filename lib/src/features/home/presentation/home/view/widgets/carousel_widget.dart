import 'package:general/src/features/home/domain/entities/carousel_entity.dart';
import '../../../../../../core/index.dart';
import '../../../../domain/entities/room_entity.dart';
import '../../bloc/get_carousel_manager/get_carousel_bloc.dart';
import '../components/carousel_page_view.dart';

class CarouselWidget extends StatelessWidget {
  final String type;
  final String source;

  const CarouselWidget({
    super.key,
    required this.type,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetCarouselBloc, GetCarouselState>(
      bloc: di<GetCarouselBloc>(),
      builder: (context, state) {
        List<CarouselEntity> baseList;
        RequestState reqState;

        switch (source) {
          case "discover":
            baseList = state.discoverCarousels;
            reqState = state.discoverState;
            break;
          case "homeMiddle":
            baseList = state.homeMiddleCarousels;
            reqState = state.homeMiddleState;
            break;
          case "live":
            baseList = state.liveCarousels;
            reqState = state.liveState;
            break;
          case "country":
            baseList = state.countryCarousels;
            reqState = state.countryState;
            break;
          case "homeTop":
          default:
            baseList = state.homeTopCarousels;
            reqState = state.homeTopState;
            break;
        }

        final hasData = baseList.isNotEmpty;
        final showLoader = reqState.isLoading;

        if (!hasData && !showLoader) return const SizedBox.shrink();

        double height;
        if (source == "live") {
          height = 130.h;
        } else if (source == "country" && !hasData) {
          height = 0;
        } else {
          height = 110.h;
        }

        return SizedBox(
          height: height,
          child: HandlingDataWidget(
            reqState: reqState,
            title: StringManager.noEventsNow.tr(),
            subTitle: StringManager.noEventsNowMsg.tr(),
            childEmpty: const SizedBox.shrink(),
            needLoadingWidget: reqState != state.countryState,
            child: hasData
                ? CarouselPageView(
                    sliders: baseList,
                    source: source,
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

class DiscoverCarouselList extends StatelessWidget {
  const DiscoverCarouselList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetCarouselBloc, GetCarouselState>(
      bloc: di<GetCarouselBloc>(),
      builder: (context, state) {
        final sliders = state.discoverCarousels;
        final hasData = sliders.isNotEmpty;

        return HandlingDataWidget(
          reqState: state.discoverState,
          title: StringManager.noEventsNow.tr(),
          subTitle: StringManager.noEventsNowMsg.tr(),
          childEmpty: const SizedBox.shrink(),
          child: hasData
              ? ListView.separated(
                  shrinkWrap: true,
                  padding: context.paddingZero(),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sliders.length,
                  itemBuilder: (context, index) {
                    final item = sliders[index];

                    return GestureDetector(
                      onTap: () {
                        Methods.printLog('item.type ${item.type}');
                        switch (item.type) {
                          case 'normal':
                            break;
                          case 'room':
                            Methods().checkIfRoomHasPassword(
                              context: context,
                              roomData: RoomEntity(
                                passwordStatus: item.myRoomData?.passwordStatus,
                                ownerId: item.ownerId,
                                id: item.myRoomData?.id ?? 0,
                                name: item.myRoomData?.name ?? "",
                                cover: item.myRoomData?.cover ?? "",
                                roomBackground: item.myRoomData?.background ?? "",
                                mode: item.myRoomData?.toString() ?? '',
                                uuidOwnerRoom: item.myRoomData?.ownerUuid ?? "",
                                giftPrice: item.myRoomData?.giftPrice ?? "",
                              ),
                            );
                            break;
                          case 'link':
                            final url = item.url ?? "";
                            if (url.contains("wa.me") ||
                                url.contains("whatsapp.com")) {
                              Methods().whatsAppLink(context, url);
                            } else if (context.mounted) {
                              Navigator.pushNamed(
                                context,
                                Routes.webViewEvents,
                                 arguments: {
                                'url': url,
                                'type': 'events',
                              },
                              );
                            }
                            break;
                          case 'event':
                            final token = Methods.getUserToken();
                            final lang = HiveManager().getData<String>(
                                  KeysManager.USER_BOX,
                                  KeysManager.LANG_CODE_KEY,
                                ) ??
                                "en";
                            const baseUrl = EndPoints.baseURL;
                            final bucketName = EndPoints.storageURL;

                            if (context.mounted && item.url?.isNotEmpty == true) {
                              final originalUri = Uri.parse(item.url!);
                              final updatedParams =
                                  Map<String, String?>.from(originalUri.queryParameters);

                              updatedParams.putIfAbsent('token', () => token);
                              updatedParams.putIfAbsent('lang', () => lang);
                              updatedParams.putIfAbsent('base_url', () => baseUrl);
                              updatedParams.putIfAbsent('bucket_name', () => bucketName);

                              final finalUri =
                                  originalUri.replace(queryParameters: updatedParams);

                              Navigator.pushNamed(
                                context,
                                Routes.webViewEvents,
                                  arguments: {
                                'url': finalUri.toString(),
                                'type': 'events',
                              },
                              );
                            }
                            break;
                        }
                      },
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(Radius.circular(12)),
                        child: ImageViewWidget(
                          url: item.img,
                          boxFit: BoxFit.fill,
                          width: ScreenUtil().screenWidth,
                          height: 110.h,
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => 4.hBox,
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}
