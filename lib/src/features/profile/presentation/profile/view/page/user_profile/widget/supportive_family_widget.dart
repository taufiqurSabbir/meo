part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class SupportiveFamilyWidget extends StatelessWidget {
  Widget widget;
  String title;
  String? image;
  SupportiveFamilyWidget(
      {super.key, required this.widget, required this.title, this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: context.paddingSymmetric(
          vertical: 10.h,
          horizontal: 10.w,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: (0.4)),
          borderRadius: 6.radius,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22.r,
              backgroundColor: Colors.white,
              child: image == null
                  ? CircleAvatar(
                      radius: 18.r,
                      backgroundColor: Colors.white,
                      // backgroundImage: AssetImage(
                      //
                      //     AssetsManager.heartWings
                      //
                      // ),
                    )
                  : ImageViewWidget(
                      url: '$image',
                      radius: 18.r,
                      height: 38.5,
                      width: 38.5,
                      boxFit: BoxFit.cover,
                    ),
            ),
            10.wBox,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextWidget(
                  title,
                  style: context.bodyMedium.w500
                      .colorExt(ColorManager.blackColor)
                      .copyWith(fontSize: 12.sp, height: 0.8),
                ),
                8.hBox,
                widget
              ],
            ),
          ],
        ));
  }
}
