import 'dart:io';
import 'package:shimmer/shimmer.dart';
import 'package:general/src/core/cache/svg_cache_manager.dart';
import 'package:general/src/core/index.dart';

class CacheSvgWidget extends StatefulWidget {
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

  const CacheSvgWidget({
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
  State<CacheSvgWidget> createState() => _CacheSvgWidgetState();
}

class _CacheSvgWidgetState extends State<CacheSvgWidget> {
  final _svgCacheManager = SvgCacheManager();
  final _isLoading = ValueNotifier<bool>(true);
  final _isError = ValueNotifier<bool>(false);

  String _cachedFilePath = '';

  @override
  void initState() {
    super.initState();
    _loadSvg();
  }

  @override
  void didUpdateWidget(covariant CacheSvgWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != oldWidget.url) _loadSvg();
  }

  Future<void> _loadSvg() async {
    _isLoading.value = true;
    _isError.value = false;

    final url = widget.url.contains('https')
        ? widget.url
        : EndPoints.getImage(widget.url);

    if (widget.url.isEmpty) {
      widget.detectError?.call();
      _isError.value = true;
      _isLoading.value = false;
      return;
    }

    try {
      final file = await _svgCacheManager.getCachedSvg(url);
      if (file != null && await file.exists()) {
        _cachedFilePath = file.path;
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
      height: widget.height,
      width: widget.width,
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        shape: widget.shape ?? BoxShape.rectangle,
        border: widget.border,
        borderRadius: widget.shape == BoxShape.circle
            ? null
            : BorderRadius.circular(widget.radius ?? 0),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.file(
            File(_cachedFilePath),
            fit: widget.boxFit ?? BoxFit.contain,
            alignment: Alignment.center,
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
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
          fit: widget.boxFit ?? BoxFit.contain,
          colorFilter: const ColorFilter.mode(
            ColorManager.grey,
            BlendMode.srcIn,
          ),
          image: AssetImage(AssetsManager.logo),
        ),
      ),
      child: widget.child,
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
