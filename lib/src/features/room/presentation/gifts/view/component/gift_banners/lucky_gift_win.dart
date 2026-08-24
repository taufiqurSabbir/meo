import 'dart:ui' as ui;
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_event.dart';
import 'package:svgaplayer_plus/parser.dart';
import 'package:svgaplayer_plus/player.dart';

class LuckyGiftWin extends StatefulWidget {
  final int winTimes;
  final String winnerImage;
  const LuckyGiftWin({
    super.key,
    required this.winTimes,
    required this.winnerImage,
  });

  @override
  State<LuckyGiftWin> createState() => _LuckyGiftWinState();
}

class _LuckyGiftWinState extends State<LuckyGiftWin>
    with SingleTickerProviderStateMixin {
  late SVGAAnimationController animationController;

  @override
  void initState() {
    animationController = SVGAAnimationController(vsync: this);
    loadAnimation();
    super.initState();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  void loadAnimation() async {
    final bannerImage = getBannerImage();
    if (bannerImage.isEmpty) {
      di<LuckyGiftWinBloc>().add(const RemoveLuckyWinEvent());
      Future.delayed(
        const Duration(milliseconds: 50),
        () {
          di<LuckyGiftWinBloc>().add(const PlayNextLuckyWinEvent());
        },
      );
      return;
    }
    final videoItem = await SVGAParser.shared.decodeFromAssets(bannerImage);

    animationController.videoItem = videoItem;
    animationController.duration = const Duration(milliseconds: 2000);

    if (widget.winTimes == 50) {
      animationController.videoItem?.dynamicItem.setHidden(true, "img_90");
    } else if (widget.winTimes == 20) {
      animationController.videoItem?.dynamicItem.setHidden(true, "img_126");

      final ByteData data =
          await rootBundle.load('assets/images/zero_image.png');
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Image image = await decodeImageFromList(bytes);
      animationController.videoItem?.dynamicItem.setImage(image, "img_124");
    }

    animationController.forward().whenComplete(
      () {
        animationController.clear();
        di<LuckyGiftWinBloc>().add(const RemoveLuckyWinEvent());
        Future.delayed(
          const Duration(milliseconds: 50),
          () {
            di<LuckyGiftWinBloc>().add(const PlayNextLuckyWinEvent());
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 20.h),
          child: CacheImageWidget(
            url: widget.winnerImage,
            width: 50,
            height: 50,
            shape: BoxShape.circle,
            boxFit: BoxFit.cover,
          ),
        ),
        35.wBox,
        SizedBox(
          width: 150.w,
          height: 100.h,
          child: SVGAImage(
            animationController,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  String getBannerImage() {
    if (widget.winTimes == 5) {
      return AssetsManager.multiple5;
    } else if (widget.winTimes == 10) {
      return AssetsManager.multiple10;
    } else if (widget.winTimes == 20) {
      return AssetsManager.multiple250;
    } else if (widget.winTimes == 50) {
      return AssetsManager.multiple500;
    } else if (widget.winTimes == 100) {
      return AssetsManager.multiple100;
    } else {
      return "";
    }
  }
}
