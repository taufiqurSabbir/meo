import 'dart:io';
import 'dart:ui' as ui;
import 'package:general/src/core/cache/image_cache_manager.dart';
import 'package:general/src/features/room/room.dart';
import '../../../../../../core/index.dart';

class NormalGamesBanner extends StatefulWidget {
  const NormalGamesBanner({
    super.key,
    required this.userImage,
    required this.username,
    required this.coins,
    required this.gameImage,
    required this.speed,
  });
  final String userImage, username, coins, gameImage, speed;

  @override
  State<NormalGamesBanner> createState() => _NormalGamesBannerState();
}

class _NormalGamesBannerState extends State<NormalGamesBanner>
    with SingleTickerProviderStateMixin {
  late SVGAAnimationController animationController;
  final AssetCacheManager _assetCacheManager = AssetCacheManager();
  @override
  void initState() {
    animationController = SVGAAnimationController(vsync: this);
    loadAnimation();
    super.initState();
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
        .decodeFromAssets(AssetsManager.bannerGameWinSVGA);

    animationController.videoItem = videoItem;

    if (widget.speed == "fast") {
      animationController.duration = const Duration(seconds: 2);
    }

    String gameImage = await _loadCachedOrRemoteAsset(widget.gameImage);
    String userImage = await _loadCachedOrRemoteAsset(widget.userImage);
    if (gameImage.isEmpty) {
      animationController.videoItem!.dynamicItem
          .setImageWithUrl(EndPoints.getImage(widget.gameImage), "game");
    } else {
      final File imageFile = File(gameImage);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      decodeImageFromList(imageBytes);
      final ui.Image image =
          await decodeImageFromList(imageBytes.buffer.asUint8List());

      animationController.videoItem!.dynamicItem.setImage(image, "game");
    }
    if (userImage.isEmpty) {
      animationController.videoItem!.dynamicItem
          .setImageWithUrl(EndPoints.getImage(widget.userImage), "sendheadimg");
    } else {
      final File imageFile = File(userImage);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      decodeImageFromList(imageBytes);
      final ui.Image image =
          await decodeImageFromList(imageBytes.buffer.asUint8List());

      animationController.videoItem!.dynamicItem.setImage(image, "sendheadimg");
    }

    animationController.videoItem!.dynamicItem.setText(
      TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
                text: widget.coins,
                style: context.bodyMedium.size(20).bold.colorExt(
                      ColorManager.whiteColor,
                    )),
          ],
        ),
      ),
      'font_ffffff_108_28_26',
    );

    animationController.videoItem!.dynamicItem.setText(
        TextPainter(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.username,
                style: context.bodyMedium.size(18).bold.colorExt(
                      ColorManager.whiteColor,
                    ),
              ),
            ],
          ),
        ),
        'sendfont_ffffff_330_30_24');

    animationController.forward().whenComplete(
      () {
        animationController.clear();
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

  @override
  Widget build(BuildContext context) {
    return SVGAImage(animationController);
  }
}
