import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

class CountryWidgetItemDialog extends StatelessWidget {
  final CountryEntity? countryEntity;
  final bool isShowFlag;
  final bool isSelected;
  final VoidCallback onTap;

  const CountryWidgetItemDialog({
    super.key,
    this.countryEntity,
    required this.onTap,
    this.isShowFlag = true,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: 5.radius,
        color: ColorManager.offWhite,
      ),
      child: Material(
        child: InkWell(
          onTap: onTap,
          borderRadius: 5.radius,
          child: Padding(
            padding: context.paddingSymmetric(horizontal: 10, vertical: 3),
            child: countryEntity == null
                ? TextWidget(
                    StringManager.all.tr(),
                    style: context.bodyMedium.colorExt(
                      isSelected
                          ? ColorManager.whiteColor
                          : ColorManager.blackColor,
                    ),
                  )
                : Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 80.w,
                            child: TextWidget(
                              countryEntity?.name ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: context.bodySmall
                                  .colorExt(
                                    ColorManager.black.withValues(alpha: 0.5),
                                  )
                                  .size(12)
                                  .bold,
                            ),
                          ),
                          4.hBox,
                          Row(
                            children: List.generate(
                              (countryEntity?.supporters?.length ?? 0)
                                  .clamp(0, 3),
                              (index) {
                                final supporter =
                                    countryEntity!.supporters![index];
                                return GestureDetector(
                                  onTap: () {
                                    Methods().userProfileNavigator(
                                      context: context,
                                      userId:
                                          '${countryEntity!.supporters![index].id}',
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.only(right: 6.w),
                                    child: ImageViewWidget(
                                      height: 24.h,
                                      width: 24.h,
                                      url: supporter.avatar ?? '',
                                      boxFit: BoxFit.cover,
                                      border: Border.all(
                                        color: ColorManager.black,
                                      ),
                                      radius: 20,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          ImageViewWidget(
                            url: countryEntity?.photo ?? '',
                            height: 15.h,
                            width: 27.5.h,
                            boxFit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
