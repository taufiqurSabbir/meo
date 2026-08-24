import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:svgaplayer_plus/svgaplayer_flutter.dart';

class LuckyNumberGameBody extends StatefulWidget {
  const LuckyNumberGameBody({super.key, required this.randomNum});

  final String randomNum;

  @override
  State<LuckyNumberGameBody> createState() => _LuckyNumberGameBodyState();
}

class _LuckyNumberGameBodyState extends State<LuckyNumberGameBody>
    with AutomaticKeepAliveClientMixin {
  static final Map<String, bool> _luckyNumShown = {};

  Timer? _timer;

  bool get _isShowFinalFace => _luckyNumShown[widget.key.toString()] ?? false;

  set _isShowFinalFace(bool value) {
    _luckyNumShown[widget.key.toString()] = value;
  }

  final List<String> luckyNum = [
    AssetsManager.luckyNum1,
    AssetsManager.luckyNum2,
    AssetsManager.luckyNum3,
    AssetsManager.luckyNum4,
    AssetsManager.luckyNum5,
    AssetsManager.luckyNum6,
    AssetsManager.luckyNum7,
    AssetsManager.luckyNum8,
    AssetsManager.luckyNum9,
  ];

  @override
  void initState() {
    super.initState();
    if (!_isShowFinalFace) {
      _timer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _isShowFinalFace = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    // _luckyNumShown.remove(widget.key.toString());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final sanitizedNum = widget.randomNum.replaceAll(RegExp(r'[^0-9]'), '');

    return Center(
      child: !_isShowFinalFace
          ? SizedBox(
              height: 35.h,
              child: SVGASimpleImage(assetsName: AssetsManager.number),
            )
          : Row(
              children: [
                TextWidget(
                  StringManager.luckyNumGame.tr(),
                  style: context.bodySmall.colorExt(ColorManager.whiteColor),
                ),
                10.wBox,
                if (sanitizedNum.isNotEmpty) ...[
                  Image.asset(
                    luckyNum[int.parse(sanitizedNum[0])],
                    scale: 10,
                  ),
                  if (sanitizedNum.length > 1)
                    Image.asset(
                      luckyNum[int.parse(sanitizedNum[1])],
                      scale: 10,
                    ),
                  if (sanitizedNum.length > 2)
                    Image.asset(
                      luckyNum[int.parse(sanitizedNum[2])],
                      scale: 10,
                    ),
                ],
              ],
            ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}