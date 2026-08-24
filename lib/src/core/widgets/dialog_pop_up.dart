import '../index.dart';

class DialogPopUp extends StatelessWidget {
  final String headerText;
  final Widget? widget;
  final VoidCallback? accpetText;
  final bool? unShowCancel;
  final bool? unShowAccept;
  final String? confirmText;
  final Color? color;
  final Color? dividerColor;

  const DialogPopUp({
    super.key,
    required this.headerText,
    this.widget,
    this.accpetText,
    this.unShowCancel,
    this.unShowAccept,
    this.color,
    this.confirmText,
    this.dividerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: 10.radius,
      ),
      child: Container(
        height: 180.h,
        width: double.infinity,
        decoration: BoxDecoration(
            borderRadius: 10.radius, color: color ?? Colors.white),
        child: Column(
          children: [
            const Spacer(
              flex: 1,
            ),
            Padding(
              padding: context.paddingSymmetric(horizontal: 10.sp),
              child: TextWidget(
                headerText,
                style: context.bodyMedium.colorExt( ColorManager.blackColor).size(17).copyWith(overflow: TextOverflow.fade)
              ),
            ),
            const Spacer(flex: 1),
            if (widget != null) widget!,
            const Spacer(flex: 1),
            Divider(
              color:dividerColor?? Colors.black..withValues(alpha: (0.12 )),

            ),
            const Spacer(flex: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (unShowCancel ?? false)
                  SizedBox(
                    height: ScreenUtil().screenHeight * 0.04,
                    width: ScreenUtil().screenWidth * 0.2,
                    child: Center(
                      child: InkWell(
                          onTap: () => Navigator.pop(context),
                          child: TextWidget(
                            StringManager.cancel.tr(),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Colors.black,
                                ),
                          )),
                    ),
                  ),
                if (unShowAccept ?? false)
                  SizedBox(
                    height: 20.h,
                    child: const VerticalDivider(
                      color: Color(0xffB5B5B5),
                      width: 2,
                    ),
                  ),
                if (unShowAccept ?? false)
                  InkWell(
                    onTap: () => accpetText!(),
                    child: SizedBox(
                      height: 4.h,
                      width: ScreenUtil().screenWidth * 0.2,
                      child: Center(
                        child: TextWidget(
                          confirmText ?? StringManager.accept.tr(),
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: Colors.red),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}
