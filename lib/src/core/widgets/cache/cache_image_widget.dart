import 'dart:io';
import 'package:shimmer/shimmer.dart';
import 'package:general/src/core/cache/image_cache_manager.dart';
import 'package:general/src/core/index.dart';

class CacheImageWidget extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final double? maxHeight;
  final double? widthLoading;
  final double? heightLoading;
  final double? widthError;
  final double? heightError;
  final double? radius;
  final double? scale;
  final BoxFit? boxFit;
  final BoxShape? shape;
  final Widget? child;
  final EdgeInsetsDirectional? padding;
  final EdgeInsetsDirectional? margin;
  final Border? border;
  final bool? isFromRoom;
  final bool? isCp;
  final bool? isBubble;
  final bool? isRoomProfile;
  final bool isStopLoadingAndError;
  final bool isStopForProfileRoom;
  final void Function()? detectError;
  final bool? isGift;

  const CacheImageWidget({
    required this.url,
    super.key,
    this.height,
    this.width,
    this.padding,
    this.shape,
    this.boxFit,
    this.margin,
    this.border,
    this.child,
    this.radius,
    this.isFromRoom,
    this.widthError,
    this.heightError,
    this.isCp,
    this.isBubble = false,
    this.isRoomProfile = false,
    this.heightLoading,
    this.scale,
    this.maxHeight,
    this.widthLoading,
    this.detectError,
    this.isStopLoadingAndError = true,
    this.isStopForProfileRoom = false,
    this.isGift = false,
  });

  @override
  State<CacheImageWidget> createState() => _CacheImageWidgetState();
}

class _CacheImageWidgetState extends State<CacheImageWidget> {
  final _assetCacheManager = AssetCacheManager();
  final _isLoading = ValueNotifier<bool>(true);
  final _isError = ValueNotifier<bool>(false);

  String _cachedFilePath = '';

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant CacheImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != oldWidget.url) _loadImage();
  }

  double? _imageWidth;
  double? _imageHeight;

  Future<void> _loadImage() async {
    _isLoading.value = true;
    _isError.value = false;

    final url = widget.url.contains('https')
        ? widget.url
        : EndPoints.getImage(widget.url);

    final appPath = EndPoints.localPath;
    final cleanKey = _assetCacheManager.extractRelativePath(url);
    final path = '$appPath/$cleanKey';
    final localFile = File(path);

    if (localFile.existsSync()) {
      _cachedFilePath = path;
      if (widget.height == null && widget.width == null) {
        final size = await Methods().getImageSize(path);
        if (size != null) {
          final imageAspectRatio = size.width / size.height;
          final containerAspectRatio =
              (ScreenUtil().screenWidth - 50.w) / (widget.maxHeight ?? 260.0);
          setState(() {
            if (imageAspectRatio > containerAspectRatio) {
              _imageWidth = (ScreenUtil().screenWidth - 50.w);
              _imageHeight =
                  (ScreenUtil().screenWidth - 50.w) / imageAspectRatio;
            } else {
              _imageHeight = widget.maxHeight ?? 260;
              _imageWidth = (widget.maxHeight ?? 260) * imageAspectRatio;
            }
          });
          Methods.printLog('image_size: $_imageWidth x $_imageHeight');
        }
      }
      _isLoading.value = false;
      return;
    }

    if (widget.url.isEmpty) {
      widget.detectError?.call();
      _isError.value = true;
      _isLoading.value = false;
      return;
    }

    try {
      final file = await _assetCacheManager.getCachedAsset(widget.url);
      if (file != null /* && await _isValidImage(file) */) {
        _cachedFilePath = file.path;
        if (widget.height == null && widget.width == null) {
          final size = await Methods().getImageSize(path);
          if (size != null) {
            final imageAspectRatio = size.width / size.height;
            final containerAspectRatio =
                (ScreenUtil().screenWidth - 50.w) / (widget.maxHeight ?? 260.0);
            setState(() {
              if (imageAspectRatio > containerAspectRatio) {
                _imageWidth = (ScreenUtil().screenWidth - 50.w);
                _imageHeight =
                    (ScreenUtil().screenWidth - 50.w) / imageAspectRatio;
              } else {
                _imageHeight = (widget.maxHeight ?? 260.0);
                _imageWidth = (widget.maxHeight ?? 260.0) * imageAspectRatio;
              }
            });
            Methods.printLog('image_size: $_imageWidth x $_imageHeight');
          }
        }

        _isError.value = false;
      } else {
        widget.detectError?.call();
        _isError.value = true;
      }
    } catch (_) {
      widget.detectError?.call();
      _isError.value = true;
    } finally {
      _isLoading.value = false;
    }
  }

 /*  Future<bool> _isValidImage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final decoded = await decodeImageFromList(bytes);
      return decoded.width > 0 && decoded.height > 0;
    } catch (_) {
      return false;
    }
  } */

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isLoading,
      builder: (_, isLoading, __) {
        if (widget.isBubble == true) {
          if (!_isError.value && _cachedFilePath.isNotEmpty) {
            return _buildSuccessWidget();
          }
          return _buildBubbleFallback();
        }

        if (isLoading && !(widget.isFromRoom ?? false)) {
          if (widget.isStopLoadingAndError == true) {
            if (widget.isRoomProfile == true) {
              return Center(child: _buildShimmer());
            } else {
              return _buildShimmer();
            }
          } else {
            return const SizedBox();
          }
        }

        return ValueListenableBuilder<bool>(
          valueListenable: _isError,
          builder: (_, isError, __) {
            if (widget.isStopForProfileRoom == false) {
              if (!isError && _cachedFilePath.isNotEmpty) {
                return _buildSuccessWidget();
              } else {
                if (widget.isGift ?? false) {
                  return const SizedBox.shrink();
                }
                return _buildErrorWidget();
              }
            } else {
              return const SizedBox();
            }
          },
        );
      },
    );
  }

  Widget _buildSuccessWidget() {
    return Container(
      height: widget.height ?? _imageHeight,
      width: widget.width ?? _imageWidth,
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        shape: widget.shape ?? BoxShape.rectangle,
        borderRadius: widget.shape == BoxShape.circle
            ? null
            : BorderRadius.circular(widget.radius ?? 0),
        image: DecorationImage(
          fit: widget.boxFit ?? BoxFit.cover,
          scale: widget.scale ?? 1,
          image: FileImage(File(_cachedFilePath)),
        ),
      ),
      child: widget.child,
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      height: widget.heightError ?? widget.height,
      width: widget.widthError ?? widget.width,
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        border: widget.border,
        shape: widget.shape ?? BoxShape.rectangle,
        borderRadius: widget.shape == BoxShape.circle
            ? null
            : BorderRadius.circular(widget.radius ?? 0),
        image: DecorationImage(
          colorFilter: const ColorFilter.mode(
            ColorManager.grey,
            BlendMode.color,
          ),
          fit: widget.boxFit ?? BoxFit.cover,
          image: AssetImage(AssetsManager.logo),
        ),
      ),
    );
  }

  Widget _buildBubbleFallback() {
    return Container(
      height: widget.height,
      width: widget.width,
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: 8.radius,
        color: const Color(0xFFD9D9D9).withOpacity(0.25),
      ),
      child: widget.child,
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: ColorManager.baseColor,
      highlightColor: ColorManager.highlightColor,
      child: Container(
        height: widget.heightLoading ?? widget.height,
        width: widget.widthLoading ?? widget.width,
        decoration: BoxDecoration(
          shape: widget.shape ?? BoxShape.rectangle,
          color: Colors.grey[300],
          borderRadius: widget.shape == BoxShape.circle
              ? null
              : BorderRadius.circular(widget.radius ?? 0),
        ),
      ),
    );
  }
}
