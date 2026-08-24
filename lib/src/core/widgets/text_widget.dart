import 'package:general/src/core/index.dart';

class TextWidget extends StatelessWidget {
  const TextWidget(
    this.text, {
    super.key,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow,
    this.style,
    this.isTranslate = true,
    this.padding,
  });

  final String text;
  final int? maxLines;
  final bool isTranslate;
  final EdgeInsetsGeometry? padding;
  final TextOverflow? overflow;
  final TextStyle? style;

  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = (style ?? context.bodyMedium).copyWith(
      fontFamily: 'NotoSans',
      fontFamilyFallback: const [
        'SegoeUI',
        'sans-serif',
      ],
    );

    return Padding(
      padding: padding ?? context.paddingZero(),
      child: Text(
        isTranslate? tr(text):text,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        style: defaultStyle,
      ),
    );
  }
}
