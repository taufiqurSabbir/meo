import 'package:general/src/core/index.dart';

class IdWithCopyIcon extends StatelessWidget {
  final String userId;
  final String? img;
  final String? specialImg;
  final String? color;
  final bool? needCopyIcon;
  final bool? isSpecial;
  final TextStyle? idStyle;
  final MainAxisAlignment? mainAxisAlignment;
  final Color? idColor;

  const IdWithCopyIcon({
    required this.userId,
    this.color,
    this.img,
    this.idStyle,
    this.specialImg,
    this.needCopyIcon = true,
    super.key,
    this.isSpecial,
    this.mainAxisAlignment,
    this.idColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: userId.toString()));
        Methods.showToast(
          context,
          message: StringManager.theTextHasBeenCopied.tr(),
        );
      },
      child: specialImg != null && specialImg != ''
          ? Row(
              mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.center,
              children: [
                ImageViewWidget(
                  url: specialImg ?? '',
                  height: 20.h,
                  width: 50.w,
                  boxFit: BoxFit.fill,
                ),
                if (needCopyIcon ?? false) ...[
                  3.wBox,
                  ImageWidget(
                    height: 12.h,
                    width: 12.w,
                    color: color != null && color!.isNotEmpty
                        ? Color((int.parse(color!.replaceAll('#', '0xff'))))
                        : ColorManager.grey,
                    image: AssetsManager.copyId,
                  ),
                ]
              ],
            )
          : color != null && color != ''
              ? Row(
                  mainAxisAlignment:
                      mainAxisAlignment ?? MainAxisAlignment.center,
                  children: [
                    if (specialImg != null && specialImg != '')
                      ImageViewWidget(
                        url: img ?? '',
                        height: 12.h,
                        width: 10.w,
                      ),
                    TextWidget(
                      ' ${userId.toString()}',
                      style: idStyle ??
                          Theme.of(context).textTheme.labelMedium!.copyWith(
                                fontSize: 15.sp,
                                height: 2.h,
                                color: color != null && color!.isNotEmpty
                                    ? Color((int.parse(
                                        color!.replaceAll('#', '0xff'))))
                                    : ColorManager.greyTextColor,
                              ),
                    ),
                    5.wBox,
                    if (needCopyIcon != false)
                      ImageWidget(
                        height: 12.h,
                        width: 12.w,
                        color: ColorManager.grey,
                        image: AssetsManager.copyId,
                      ),
                  ],
                )
              : Row(
                  mainAxisAlignment:
                      mainAxisAlignment ?? MainAxisAlignment.center,
                  children: [
                    TextWidget(
                      'ID: ${userId.toString()}',
                      style: idStyle ??
                          Theme.of(context).textTheme.labelMedium!.copyWith(
                                fontSize: 15.sp,
                                height: 2.h,
                                color: idColor ?? ColorManager.greyTextColor,
                              ),
                    ),
                    5.wBox,
                    if (needCopyIcon != false)
                      ImageWidget(
                        height: 12.h,
                        width: 12.w,
                        color: idColor ?? ColorManager.greyColor,
                        image: AssetsManager.copyId,
                      ),
                  ],
                ),
    );
  }
}
