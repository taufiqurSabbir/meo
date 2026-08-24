import 'dart:io';
import 'dart:ui' as ui;
import 'package:general/src/core/cache/image_cache_manager.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class LuckyGiftBannerForWaka extends StatefulWidget {
  final Map<String, dynamic> data;

  const LuckyGiftBannerForWaka({
    super.key,
    required this.data,
  });
  @override
  State<LuckyGiftBannerForWaka> createState() => _LuckyGiftBannerForWakaState();
}

class _LuckyGiftBannerForWakaState extends State<LuckyGiftBannerForWaka>
    with TickerProviderStateMixin {
  late AnimationController luckWinnerGiftBannerController;
  late Animation<Offset> offsetAnimationLuckyWinnerGiftBanner;
  late SVGAAnimationController animationController;
  final AssetCacheManager _assetCacheManager = AssetCacheManager();

  @override
  void initState() {
    super.initState();
    animationController = SVGAAnimationController(vsync: this);
    loadAnimation();

    if (widget.data['speed'] == "normal") {
      luckWinnerGiftBannerController = AnimationController(
        duration: const Duration(seconds: 4), // 2s in, 1s stay, 2s out
        vsync: this,
      );
    } else {
      luckWinnerGiftBannerController = AnimationController(
        duration: const Duration(seconds: 2), // 2s in, 1s stay, 2s out
        vsync: this,
      );
    }

    offsetAnimationLuckyWinnerGiftBanner = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(1.0, 0.0), // off-screen right
          end: const Offset(0.0, 0.0), // center
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: ConstantTween<Offset>(
          const Offset(0.0, 0.0), // pause at center
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0.0, 0.0),
          end: const Offset(-1.0, 0.0), // off-screen left
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
    ]).animate(luckWinnerGiftBannerController);

    luckWinnerGiftBannerController.forward().whenComplete(
      () {
        di<FetchUserDataBloc>().add(const ShowBannerInAppEvent(bannerData: {}));
        if (GiftController().userBannerData.isNotEmpty) {
          GiftController().userBannerData.removeAt(0);
          if (GiftController().userBannerData.isEmpty) {
            di<FetchUserDataBloc>()
                .add(const ShowBannerInAppEvent(bannerData: {}));
          } else {
            Future.delayed(
              const Duration(milliseconds: 300),
              () {
                GiftController().showNextBanner();
              },
            );
          }
        }
      },
    );
  }

  Future<String> _loadCachedOrRemoteAsset(String path) async {
    File? assetFile;
    try {
      assetFile = await _assetCacheManager.getCachedAsset(
        path,
      );
      if (assetFile != null) {
        path = assetFile.path;
      }
    } catch (error) {
      Methods.printLog("failed_to_load_asset");
    }
    return assetFile?.path ?? "";
  }

  void loadAnimation() async {
    final videoItem = await SVGAParser.shared
        .decodeFromAssets(AssetsManager.luckyGiftBannerForWaka);

    animationController.videoItem = videoItem;
    String senderImage =
        await _loadCachedOrRemoteAsset(widget.data["uImg"] ?? "");

    if (senderImage.isEmpty) {
      await animationController.videoItem?.dynamicItem.setImageWithUrl(
          EndPoints.getImage(widget.data["uImg"] ?? ""), "avatar");
    } else {
      final File imageFile = File(senderImage);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      decodeImageFromList(imageBytes);
      final ui.Image image =
          await decodeImageFromList(imageBytes.buffer.asUint8List());

      animationController.videoItem?.dynamicItem.setImage(image, "avatar");
    }

    animationController.videoItem?.dynamicItem.setText(
        TextPainter(
            text: TextSpan(
          children: [
            TextSpan(
              text: widget.data["gNum"].toString(),
              style: TextStyle(
                fontFamily: "BungeeSpice",
                fontSize: 40.sp,
              ),
            ),
          ],
        )),
        'number1_1');

    animationController.forward().whenComplete(() {
      animationController.clear();
    });
  }

  @override
  void dispose() {
    luckWinnerGiftBannerController.dispose();
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: luckWinnerGiftBannerController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            offsetAnimationLuckyWinnerGiftBanner.value.dx *
                MediaQuery.of(context).size.width,
            offsetAnimationLuckyWinnerGiftBanner.value.dy,
          ),
          child: SizedBox(
            height: 70.h,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SVGAImage(
                  animationController,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: context.paddingOnly(top: 25.h, start: 55.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: 100.w,
                            ),
                            child: Text(
                              widget.data["uName"] ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorManager.white,
                                fontSize: 12.sp,
                                decoration: TextDecoration.none,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            " sends lucky gift ",
                            style: context.bodyMedium.copyWith(
                              color: ColorManager.white,
                              fontSize: 12.sp,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.data["gNum"] ?? ""}',
                            style: context.bodyMedium.copyWith(
                              fontFamily: "BungeeSpice",
                              fontSize: 13.sp,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          Text(
                            " times returns ",
                            style: context.bodyMedium.copyWith(
                              color: ColorManager.white,
                              fontSize: 12.sp,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          Text(
                            widget.data["per"].toString(),
                            style: TextStyle(
                              fontFamily: "BungeeSpice",
                              fontSize: 13.sp,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          Text(
                            " coins",
                            style: TextStyle(
                              color: ColorManager.white,
                              fontSize: 12.sp,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
