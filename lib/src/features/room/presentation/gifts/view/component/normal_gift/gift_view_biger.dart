import 'dart:io';
import 'package:general/src/core/cache/alpha_cache_manager.dart';
import 'package:general/src/core/cache/svga_cache_manager.dart';
import 'package:general/src/core/cache/vap_cache_manager.dart';
import 'package:general/src/core/cache/video_cache_manager.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';

class PageViewGiftWidget<T extends GiftsEntity> extends StatelessWidget {
  final List<T> data;
  final RequestState state;
  final TypeGift giftType;
  final String message;
  final String userCoins;
  final MyDataModel myData;

  const PageViewGiftWidget({
    super.key,
    required this.myData,
    required this.data,
    required this.giftType,
    required this.userCoins,
    required this.state,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case RequestState.loaded:
        return _buildGiftGrid(context);
      case RequestState.loading:
        return const Center(child: LoadingView());
      default:
        return const ErrorView();
    }
  }

  Widget _buildGiftGrid(BuildContext context) {
    return Padding(
      padding: context.paddingAll(10),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio: 0.745,
          crossAxisCount: 4,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: data.length,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final gift = data[index];
          final isBagItem = giftType == TypeGift.bag;

          return GiftCard(
            gift: gift,
            index: index,
            myDataModel: myData,
            isBagItem: isBagItem,
            isVipGift: giftType == TypeGift.vip,
          );
        },
      ),
    );
  }
}

class GiftCard extends StatefulWidget {
  final GiftsEntity gift;
  final int index;
  final MyDataModel myDataModel;
  final bool isBagItem;
  final bool isVipGift;

  const GiftCard({
    super.key,
    required this.gift,
    required this.index,
    required this.myDataModel,
    this.isBagItem = false,
    this.isVipGift = false,
  });

  @override
  State<GiftCard> createState() => _GiftCardState();
}

class _GiftCardState extends State<GiftCard> {
  final ValueNotifier<double?> downloadProgress = ValueNotifier<double?>(null);

  bool _canSendGift(BuildContext context) {
    if (widget.isVipGift && widget.myDataModel.vip1?.level == 0) {
      Methods.showToast(
        context,
        message: StringManager.vipLevelGift(level: widget.gift.vipLevel ?? 0),
        isError: true,
      );
      return false;
    }
    final myLevel = widget.myDataModel.vip1?.level ?? 0;

    if (widget.gift.vipLevel != null && widget.gift.vipLevel! > myLevel) {
      Methods.showToast(
        context,
        message: StringManager.vipLevelGift(level: widget.gift.vipLevel ?? 0),
        isError: true,
      );
      return false;
    }
    return true;
  }

  Future<void> _handleGiftTap(BuildContext context, GiftState state) async {
    if (!_canSendGift(context)) return;

    if (GiftBottomBar.typeCandy.value == TypeCandy.non) {
      if (state.numOfGift == widget.index) {
        GiftScreen.chosenGift = null;
        di<GiftBloc>().add(
          const ChangeGiftDataEvent(numOfGift: -1, giftId: -1, giftPrice: -1),
        );
      } else {
        GiftScreen.chosenGift = widget.gift;
        di<GiftBloc>().add(
          ChangeGiftDataEvent(
            numOfGift: widget.index,
            giftId: widget.gift.id,
            giftPrice: widget.gift.price,
          ),
        );
      }
    }

    if (downloadProgress.value != null) return;

    final giftUrl = widget.gift.showImg ?? '';
    final isSvga = widget.gift.giftType == 'svga';
    final isMp4 = widget.gift.giftType == 'mp4';
    final isVap = widget.gift.giftType == 'vap';
    final isAlpha = widget.gift.giftType == 'alpha';

    File? cachedFile;
    if (isSvga) {
      cachedFile = await SVGAAssetCacheManager().isExistFile(giftUrl);
    } else if (isMp4) {
      cachedFile = await VideoAssetCacheManager().isExistFile(giftUrl);
    } else if (isVap) {
      cachedFile = await VapAssetCacheManager().isExistFile(giftUrl);
    } else if (isAlpha) {
      cachedFile = await AlphaAssetCacheManager().isExistFile(giftUrl);
    }

    if (cachedFile == null) {
      downloadProgress.value = 0.0;

      void callback(int received, int total) {
        if (total != -1) {
          downloadProgress.value = received / total;
        }
      }

      if (isSvga) {
        await SVGAAssetCacheManager().downloadWithProgress(
          EndPoints.getImage(giftUrl),
          onReceiveProgress: callback,
        );
      } else if (isMp4) {
        await VideoAssetCacheManager().downloadWithProgress(
          EndPoints.getImage(giftUrl),
          onReceiveProgress: callback,
        );
      } else if (isVap) {
        await VapAssetCacheManager().downloadWithProgress(
          EndPoints.getImage(giftUrl),
          onReceiveProgress: callback,
        );
      } else if (isAlpha) {
        await AlphaAssetCacheManager().downloadWithProgress(
          EndPoints.getImage(giftUrl),
          onReceiveProgress: callback,
        );
      }

      downloadProgress.value = null;
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GiftBloc, GiftState>(
      bloc: di<GiftBloc>(),
      builder: (context, state) {
        final isSelected = state.numOfGift == widget.index;

        return InkWell(
          onTap: () => _handleGiftTap(context, state),
          child: Container(
            padding: context.paddingAll(5),
            decoration: BoxDecoration(
              borderRadius: 5.radius,
              border: Border.all(
                color: isSelected
                    ? ColorManager.primary
                    : ColorManager.transparent,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildImage(),
                    8.0.hBox,
                    _buildName(context),
                    if (widget.isBagItem) _buildExpiry(context),
                    if (widget.isBagItem) 0.5.hBox,
                    if (!widget.isBagItem) _buildPrice(context),
                    if (widget.isBagItem) _buildQuantity(context),
                  ],
                ),

                /// Progress Overlay using ValueListenableBuilder
                ValueListenableBuilder<double?>(
                  valueListenable: downloadProgress,
                  builder: (_, value, __) {
                    if (value == null) return const SizedBox.shrink();

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: 15.radius,
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: LinearProgressIndicator(
                            value: value,
                            backgroundColor: const Color(0x73000000),
                            color: ColorManager.white,
                            minHeight: 7.h,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage() {
    return Center(
      child: ClipRRect(
        borderRadius: 10.radius,
        child: ImageViewWidget(
          boxFit: BoxFit.contain,
          url: widget.gift.img ?? '',
          height: 50.h,
          width: 50.w,
        ),
      ),
    );
  }

  Widget _buildName(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: 5.w, maxWidth: 60.w),
      child: Text(
        widget.gift.name ?? '',
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        style: context.bodyMedium.size(12).bold.colorExt(ColorManager.white),
      ),
    );
  }

  Widget _buildPrice(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(AssetsManager.coinPayment, scale: 7.5),
          6.hBox,
          FittedBox(
            child: Text(
              widget.gift.price?.toString() ?? '',
              style: context.bodyMedium
                  .size(10)
                  .colorExt(ColorManager.orange)
                  .bold
                  .copyWith(height: 0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiry(BuildContext context) {
    return Container(
      padding: context.paddingSymmetric(horizontal: 5.0),
      decoration: BoxDecoration(
        color: ColorManager.primary,
        borderRadius: 50.radius,
      ),
      child: TextWidget(
        "Expires in: ${widget.gift.expiry ?? 0}",
        style: context.bodySmall.colorExt(ColorManager.white).size(8),
        maxLines: 2,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildQuantity(BuildContext context) {
    return Container(
      padding: context.paddingSymmetric(horizontal: 5.0, vertical: 1.0),
      child: TextWidget(
        "x ${widget.gift.quantity ?? 0}",
        style: context.bodySmall.colorExt(ColorManager.white).size(10),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    );
  }
}
