import '../index.dart';

class ErrorDialog extends StatelessWidget {
  final String headerText;
  final String redText;
  final Widget widget;
  final VoidCallback cancelText;


  const ErrorDialog({super.key,
    required this.headerText,
    required this.redText,
    required this.widget,
    required this.cancelText,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Container(
        height: 150.h,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xffEFFFDB),
              Color(0xffFFF1CC),
            ]
          ),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          children: [
            SizedBox(height: 10.h),

            TextWidget(
                headerText,
                style: context.bodyMedium.size(17).w500.colorExt(ColorManager.blackColor),
            ),

            SizedBox(height: 10.h),

            SizedBox(
                height: 10.h,
                child: widget,
            ),

            SizedBox(height: 50.h),

            Divider(
              color: Colors.black..withValues(alpha: (0.12 )),
            ),

            InkWell(
              onTap: ()=>cancelText(),
              child: SizedBox(
                width:  66.w,
                child: Center(
                  child: TextWidget(
                      redText,
                      style: context.bodyMedium.colorExt(const Color(0xffFF0000)).size(18).w600

                  ),
                ),
              ),
            )

          ],
        ),
      ),
    );
  }
}
