import 'dart:io';
import 'package:general/src/core/cache/image_cache_manager.dart';
import 'package:general/src/core/index.dart';
import 'dart:ui' as ui;
import 'package:general/src/features/room/room.dart';

class GiftBannerWidgetNew extends StatefulWidget {
  final RoomVisitorModel sendDataUser;
  final RoomVisitorModel receiverDataUser;
  final String giftImage;
  final bool isPassword;
  final String giftPrice;
  final String speed;

  const GiftBannerWidgetNew({
    super.key,
    required this.isPassword,
    required this.sendDataUser,
    required this.receiverDataUser,
    required this.giftImage,
    required this.speed,
    required this.giftPrice,
  });

  @override
  State<GiftBannerWidgetNew> createState() => _GiftBannerWidgetNewState();
}

class _GiftBannerWidgetNewState extends State<GiftBannerWidgetNew>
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

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  void loadAnimation() async {
    final videoItem =
        await SVGAParser.shared.decodeFromAssets(getBannerImage());

    animationController.videoItem = videoItem;

    if (widget.speed == "fast") {
      animationController.duration = const Duration(seconds: 2);
    }

    String senderImage =
        await _loadCachedOrRemoteAsset(widget.sendDataUser.image ?? '');
    String receiverImage =
        await _loadCachedOrRemoteAsset(widget.receiverDataUser.image ?? '');
    if (senderImage.isEmpty) {
      animationController.videoItem!.dynamicItem.setImageWithUrl(
          EndPoints.getImage(widget.sendDataUser.image ?? ''), "avator2");
    } else {
      final File imageFile = File(senderImage);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      decodeImageFromList(imageBytes);
      final ui.Image image =
          await decodeImageFromList(imageBytes.buffer.asUint8List());

      animationController.videoItem!.dynamicItem.setImage(image, "avator2");
    }
    if (receiverImage.isEmpty) {
      animationController.videoItem!.dynamicItem.setImageWithUrl(
          EndPoints.getImage(widget.receiverDataUser.image ?? ''), "avator1");
    } else {
      final File imageFile = File(receiverImage);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      decodeImageFromList(imageBytes);
      final ui.Image image =
          await decodeImageFromList(imageBytes.buffer.asUint8List());

      animationController.videoItem!.dynamicItem.setImage(image, "avator1");
    }

    animationController.videoItem!.dynamicItem.setText(
        TextPainter(
            text: TextSpan(
          children: [
            TextSpan(
                text: ' ${StringManager.received.tr()} ',
                style: context.bodyMedium.colorExt(Colors.black).size(30)),
            TextSpan(
                text:
                    '${widget.giftPrice.isNotEmpty ? widget.giftPrice.length > 8 ? widget.giftPrice.substring(0, 7) : widget.giftPrice : ''} ${StringManager.coins_.tr()}',
                style: context.bodyMedium.colorExt(Colors.black).size(30)),
          ],
        )),
        'name');

    animationController.forward().whenComplete(() {
      animationController.clear();
      di<FetchUserDataBloc>().add(const ShowBannerInAppEvent(bannerData: {}));
      if (GiftController().userBannerData.isNotEmpty) {
        GiftController().userBannerData.removeAt(0);
        if (GiftController().userBannerData.isEmpty) {
          di<FetchUserDataBloc>()
              .add(const ShowBannerInAppEvent(bannerData: {}));
        } else {
          Future.delayed(const Duration(milliseconds: 300), () {
            GiftController().showNextBanner();
          });
        }
      }
    });
  }

  String getBannerImage() {
    if (int.parse(widget.giftPrice) <= 10000) {
      return AssetsManager.bannerRoom1;
    } else if (int.parse(widget.giftPrice) <= 20000) {
      return AssetsManager.bannerRoom2;
    } else {
      return AssetsManager.bannerRoom3;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ScreenUtil().screenWidth,
      height: 80.h,
      color: ColorManager.transparent,
      child: SVGAImage(
        animationController,
        fit: BoxFit.cover,
      ),
    );
  }
}
