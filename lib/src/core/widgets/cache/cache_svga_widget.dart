import 'dart:io';
import 'package:general/src/core/cache/svga_cache_manager.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';
import 'package:shimmer/shimmer.dart';

class CacheSvgaWidget extends StatefulWidget {
  final String url;
  final double? height, width;
  final bool isShowGift;
  final BoxFit? boxFit;
  final bool? isNeedLoading;
  final BoxShape? shape;
  final double? radius;
  final bool isStopErrorAndLoadingFrame;
  final void Function()? detectError;
  final bool isStopForProfileRoom;

  const CacheSvgaWidget({
    required this.url,
    this.height,
    this.boxFit,
    this.width,
    this.isNeedLoading,
    this.shape,
    this.radius,
    this.detectError,
    this.isShowGift = false,
    this.isStopErrorAndLoadingFrame = true,
    this.isStopForProfileRoom = true,
    super.key,
  });

  @override
  CacheSvgaWidgetState createState() => CacheSvgaWidgetState();
}

class CacheSvgaWidgetState extends State<CacheSvgaWidget>
    with TickerProviderStateMixin {
  final SVGAAssetCacheManager _svgaCacheManager = SVGAAssetCacheManager();
  final SVGAParser _parser = const SVGAParser();
  SVGAAnimationController? _animationController;

  final ValueNotifier<bool> _isLoading = ValueNotifier(true);
  final ValueNotifier<String?> _isError = ValueNotifier(null);
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _loadSvga();
  }

  @override
  void didUpdateWidget(CacheSvgaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != oldWidget.url) {
      _loadSvga();
    }
  }

  Future<void> _loadSvga() async {
    if (_isDisposed) return;

    final url = widget.url.contains('https')
        ? widget.url
        : EndPoints.getImage(widget.url);

    _isLoading.value = true;
    _isError.value = null;

    File? file;

    try {
      file = await _svgaCacheManager.getCachedAsset(url);

      if (file != null && await file.exists()) {
        final Uint8List bytes = await file.readAsBytes();
        final MovieEntity movie = await _parser.decodeFromBuffer(bytes);

        _disposeAnimationController();

        if (_isDisposed) return;

        _animationController = SVGAAnimationController(vsync: this)
          ..videoItem = movie;

        if (widget.isShowGift) {
          _animationController?.forward().whenComplete(() {
            _handleGiftQueue();
            _animationController?.videoItem = null;
          });
        } else {
          _animationController?.repeat();
        }

        if (mounted) _isLoading.value = false;
      } else {
        _handleErrorWithGiftFallback("svga_file_not_found");
      }
    } catch (error) {
      _handleErrorWithGiftFallback("failed_to_load_svga");
    }
  }

  void _handleGiftQueue() {
    di<GiftBloc>().add(
      const ShowGiftsEvent(
        pathGift: "",
        isShowGift: false,
        giftType: ShowGiftType.svga,
      ),
    );

    if (GiftController().normalGiftsToShow.isNotEmpty) {
      GiftController().normalGiftsToShow.removeAt(0);

      if (GiftController().normalGiftsToShow.isEmpty) {
        di<GiftBloc>().add(const ShowGiftsEvent(
          pathGift: "",
          isShowGift: false,
          giftType: ShowGiftType.svga,
        ));
      } else {
        final gift = GiftController().normalGiftsToShow[0];
        _showNextGift(gift);
      }
    }
  }

  void _showNextGift(Map<String, dynamic> gift) {
    final type = gift['giftType'];
    final path = gift['pathGift'];
    final isFamous = gift['isFamousGift'];
    final wappelImage = gift['wappel']['wappelImage'] ?? '';

    Future.delayed(
      Duration(milliseconds: type == 'svga' ? 650 : 100),
      () {
        if (type == 'alpha') {
          di<AlphaGiftManagerBloc>().add(
            ShowAlphaGift(imgFile: path, isFamousGift: isFamous),
          );
        } else {
          di<GiftBloc>().add(
            ShowGiftsEvent(
              isShowGift: true,
              pathGift: path,
              isFamousGift: isFamous,
              giftType: _mapGiftType(type),
            ),
          );
        }

        if (wappelImage.isNotEmpty) {
          ShowEntroWidget.showEntro.value = gift['wappel'];
        }
      },
    );
  }

  ShowGiftType _mapGiftType(String type) {
    switch (type) {
      case 'alpha':
        return ShowGiftType.alpha;
      case 'vap':
        return ShowGiftType.vap;
      case 'mp4':
        return ShowGiftType.mp4;
      default:
        return ShowGiftType.svga;
    }
  }

  void _handleErrorWithGiftFallback(String message) {
    _handleGiftQueue();
    if (mounted) {
      _isLoading.value = false;
      widget.detectError?.call();
      _isError.value = message;
    }
  }

  void _disposeAnimationController() {
    _animationController?.stop();
    _animationController?.dispose();
    _animationController = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _disposeAnimationController();
    _isLoading.dispose();
    _isError.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isLoading,
      builder: (context, isLoading, child) {
        if (isLoading &&
            (widget.isStopErrorAndLoadingFrame ||
                widget.isStopForProfileRoom)) {
          return widget.isNeedLoading == true
              ? Shimmer.fromColors(
                  baseColor: ColorManager.baseColor,
                  highlightColor: ColorManager.highlightColor,
                  child: Container(
                    height: widget.height ?? 200,
                    width: widget.width ?? 200,
                    decoration: BoxDecoration(
                      shape: widget.shape ?? BoxShape.rectangle,
                      color: Colors.grey[300],
                      borderRadius: widget.shape == BoxShape.circle
                          ? null
                          : BorderRadius.circular(widget.radius ?? 0),
                    ),
                  ),
                )
              : SizedBox(
                  height: widget.height ?? 200,
                  width: widget.width ?? 200,
                );
        }

        return ValueListenableBuilder<String?>(
          valueListenable: _isError,
          builder: (context, isError, child) {
            if (isError != null &&
                (widget.isStopErrorAndLoadingFrame ||
                    widget.isStopForProfileRoom)) {
              return SizedBox(
                height: widget.height ?? 200,
                width: widget.width ?? 200,
              );
            }

            return _isDisposed || _animationController == null
                ? const SizedBox()
                : SizedBox(
                    height: widget.height,
                    width: widget.width,
                    child: SVGAImage(
                      _animationController!,
                      fit: widget.boxFit ?? BoxFit.contain,
                      clearsAfterStop: false,
                    ),
                  );
          },
        );
      },
    );
  }
}
