import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

class CountryWidget extends StatelessWidget {
  final CountryEntity? countryEntity;
  final bool isShowFlag;
  final bool isSelected;
  final VoidCallback onTap;

  const CountryWidget({
    super.key,
    this.countryEntity,
    required this.onTap,
    this.isShowFlag = true,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: context.paddingSymmetric(horizontal: 5),
      decoration: BoxDecoration(
        borderRadius: 4.radius,
        color: ColorManager.whiteGrey5,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: 30.radius,
        child: Padding(
          padding: context.paddingSymmetric(horizontal: 9.0, vertical: 5),
          child: countryEntity == null
              ? TextWidget(
                  StringManager.all.tr(),
                  style: context.bodyMedium.colorExt(
                    isSelected ? ColorManager.whiteColor : ColorManager.black,
                  ),
                )
              : Row(
                  children: [
                    ImageViewWidget(
                      url: countryEntity?.photo ?? '',
                      height: 15.h,
                      width: 27.5.h,
                      boxFit: BoxFit.cover,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
