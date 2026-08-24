import 'dart:developer';
import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:svgaplayer_plus/svgaplayer_flutter.dart';

class ShowSVGA extends StatefulWidget {
  final double? width;
  final double? height;
  final String? url;
  final BoxFit? fit;
  final String? svgaAssetPath;
  final File? fileCacheSvga;
  final bool? isNeedToRepeat;
  final bool isPlaying;
  final bool isPhoto;
  final String? assetImage;

  const ShowSVGA({
    super.key,
    this.width,
    this.height,
    this.url,
    this.svgaAssetPath,
    this.fileCacheSvga,
    this.fit,
    this.isNeedToRepeat,
    this.assetImage,
    this.isPlaying = true,
    this.isPhoto = false,
  });

  @override
  ShowSVGAState createState() => ShowSVGAState();
}

class ShowSVGAState extends State<ShowSVGA> with TickerProviderStateMixin {
  late final SVGAAnimationController animationController;
  final Map<String, String> _imageCache = {};

  String? _lastAssetPath;
  String? _lastUrl;
  File? _lastFile;

  @override
  void initState() {
    super.initState();
    animationController = SVGAAnimationController(vsync: this);
    _initSvgaController(
      url: widget.url,
      isNeedToRepeat: widget.isNeedToRepeat,
      svgaAssetPath: widget.svgaAssetPath,
      fileCacheSvga: widget.fileCacheSvga,
    );
  }

  @override
  void didUpdateWidget(ShowSVGA oldWidget) {
    super.didUpdateWidget(oldWidget);

    // لو وقفنا/شغلنا
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (!widget.isPlaying) {
        animationController.stop();
      } else {
        _initSvgaController(
          url: widget.url,
          isNeedToRepeat: widget.isNeedToRepeat,
          svgaAssetPath: widget.svgaAssetPath,
          fileCacheSvga: widget.fileCacheSvga,
        );
      }
    } else if (widget.svgaAssetPath != _lastAssetPath ||
        widget.fileCacheSvga?.path != _lastFile?.path ||
        widget.url != _lastUrl) {
      _initSvgaController(
        url: widget.url,
        isNeedToRepeat: widget.isNeedToRepeat,
        svgaAssetPath: widget.svgaAssetPath,
        fileCacheSvga: widget.fileCacheSvga,
      );
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: widget.isPhoto == true
          ? Image.asset(widget.assetImage ?? '')
          : RepaintBoundary(
              child: SVGAImage(
                animationController,
                fit: widget.fit ?? BoxFit.contain,
                clearsAfterStop: false,
              ),
            ),
    );
  }

  Future<void> _initSvgaController({
    String? url,
    bool? isNeedToRepeat,
    String? svgaAssetPath,
    File? fileCacheSvga,
  }) async {
    try {
      animationController.videoItem = null;

      if (svgaAssetPath != null && svgaAssetPath != _lastAssetPath) {
        final videoItem =
            await SVGAParser.shared.decodeFromAssets(svgaAssetPath);
        _playAnimation(videoItem, isNeedToRepeat);
        _lastAssetPath = svgaAssetPath;
        _lastUrl = null;
        _lastFile = null;
        return;
      }

      if (fileCacheSvga != null &&
          await fileCacheSvga.exists() &&
          fileCacheSvga.path != _lastFile?.path) {
        final bytes = await fileCacheSvga.readAsBytes();
        final videoItem = await SVGAParser.shared.decodeFromBuffer(bytes);
        _playAnimation(videoItem, isNeedToRepeat);
        _lastFile = fileCacheSvga;
        _lastAssetPath = null;
        _lastUrl = null;
        return;
      }

      if (url != null && url != _lastUrl) {
        final cachedFile = await cachedImage(url);
        final bytes = await cachedFile.readAsBytes();
        final videoItem = await SVGAParser.shared.decodeFromBuffer(bytes);
        _playAnimation(videoItem, isNeedToRepeat);
        _lastUrl = url;
        _lastAssetPath = null;
        _lastFile = null;
      }
    } catch (e) {
      if (kDebugMode) {
        log("SVGA load error: $e");
      }
    }
  }

  void _playAnimation(MovieEntity videoItem, bool? needToRepeat) {
    animationController.videoItem = videoItem;

    if (!widget.isPlaying) {
      animationController.stop();
      return;
    }

    if (needToRepeat == false) {
      animationController.forward().whenComplete(() {
        animationController.stop();
      });
    } else {
      animationController.repeat();
    }
  }

  Future<File> cachedImage(String url) async {
    final String fileId = url.hashCode.toString();

    if (_imageCache.containsKey(url)) {
      final cachedPath = _imageCache[url]!;
      final cachedFile = File(cachedPath);
      if (await cachedFile.exists()) return cachedFile;
    }

    final appDir = await getApplicationDocumentsDirectory();
    final String filePath = '${appDir.path}/$fileId';
    final File file = File(filePath);

    if (await file.exists() && await file.length() > 0) {
      _imageCache[url] = filePath;
      return file;
    }

    final response = await http.get(Uri.parse(url));
    await file.writeAsBytes(response.bodyBytes);
    _imageCache[url] = filePath;
    return file;
  }
}
