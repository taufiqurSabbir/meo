import 'package:general/src/core/index.dart';

class FamilyAgencyGradientCard extends StatelessWidget {
  final String title;
  final String image;
  final String backgroundImage;
  final String? number;
  final String agencyID;
  final bool? isAgency;
  final void Function()? onTap;
  final Color? color;
  final List<String>? topStars;
  final Widget? endWidget;

  const FamilyAgencyGradientCard({
    super.key,
    required this.title,
    required this.onTap,
    required this.image,
    required this.backgroundImage,
    this.number,
    this.color,
    required this.agencyID,
    this.isAgency,
    this.endWidget,
    this.topStars,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: context.paddingAll(10),
        width: ScreenUtil().screenWidth,
        decoration: BoxDecoration(
          borderRadius: 10.radius,
          image: DecorationImage(
            image: AssetImage(
              backgroundImage,
            ),
            fit: BoxFit.fill,
          ),
        ),
        child: Row(
          children: [
            5.wBox,
            ImageViewWidget(
              url: EndPoints.getImage(image),
              height: 60.h,
              width: 60.w,
              radius: 4,
              boxFit: BoxFit.cover,
            ),
            5.wBox,
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ScreenUtil().screenWidth / 2.75,
                  ),
                  child: TextWidget(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: context.bodyMedium
                        .size(14)
                        .colorExt(color ?? ColorManager.blackColor),
                  ),
                ),
                3.5.hBox,
                TextWidget(
                  "${isAgency ?? false ? StringManager.agencyID.tr() : StringManager.familyID.tr()}: $agencyID",
                  style: context.bodyMedium
                      .size(12)
                      .colorExt(ColorManager.grayMouce),
                ),
                3.5.hBox,
                if (number != null &&
                    number.toString().isNotEmpty &&
                    number.toString() != '0')
                  Container(
                    padding:
                        context.paddingSymmetric(horizontal: 10, vertical: 2.5),
                    decoration: BoxDecoration(
                      borderRadius: 4.radius,
                      color: ColorManager.black.withValues(alpha: (0.2)),
                    ),
                    child: TextWidget(
                      "${StringManager.memeberCount.tr()}: $number",
                      style: context.bodyMedium
                          .size(8)
                          .colorExt(ColorManager.blackColor),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            SizedBox(width: 60.w, child: endWidget ?? const SizedBox()),
            5.wBox,
          ],
        ),
      ),
    );
  }
}
