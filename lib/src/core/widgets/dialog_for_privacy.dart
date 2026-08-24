import '../index.dart';

class DialogForPrivacyScreen extends StatelessWidget {
  final BuildContext buildContext;
  final bool flag;

  final void Function() confirm;
  final String text;

  const DialogForPrivacyScreen({
    super.key,
    required this.buildContext,
    required this.confirm,
    required this.text,
    required this.flag,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 25.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Container(
        height: 145.h,
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(10.r)),
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: context.paddingAll(
            15.h,
          ),
          child: Column(
            children: [
              TextWidget(
                StringManager.advice.tr(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              10.hBox,
              TextWidget(
                text,
                maxLines: 2,
                style: context.bodyMedium.w500.colorExt(ColorManager.blackColor),
              ),
              const Spacer(),
              Padding(
                padding: context.paddingSymmetric(
                  horizontal: 10.h,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ButtonWidget(
                      onPressed: () => Navigator.pop(context),
                      fontSize: context.bodyMedium.fontSize,
                      width: 85.w,
                      height: 30.h,
                      backgroundColor: ColorManager.redAccount,
                      padding: context.paddingSymmetric(
                        vertical: 1.h,
                        horizontal: 0.4.w,
                      ),
                      title: StringManager.cancel.tr(),
                    ),
                    ButtonWidget(
                      onPressed: flag ? confirm : () {},
                      fontSize: context.bodyMedium.fontSize,
                      width: 85.w,
                      height: 30.h,
                      backgroundColor:
                          flag ? ColorManager.greenChat1 : ColorManager.grey,
                      padding: context.paddingSymmetric(
                        vertical: 1.h,
                        horizontal: 0.4.w,
                      ),
                      title: StringManager.active.tr(),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
