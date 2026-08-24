part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';


class BuildProfileTab extends StatelessWidget {
  final String title, action;
  const BuildProfileTab({super.key, required this.title, required this.action});

  @override
  Widget build(BuildContext context) {
    return  ListTile(

      contentPadding:  EdgeInsets.zero,
      title: TextWidget(
        title,
        style: context.bodyMedium.w700.colorExt(ColorManager.whiteColor).copyWith(
          fontSize: 11.sp
        )
      ),
      trailing: SizedBox(
        width: 80.w,
        child: Row(
          children: [
            const Spacer(),
            TextWidget(
                action,
                style: context.bodyMedium.w500.colorExt(ColorManager.grayTextColor).copyWith(
                    fontSize: 11.sp
                )
            ),
             10.wBox,
             Icon(Icons.arrow_forward_ios,color: ColorManager.secondaryTextColor,size: 13.h,)
          ],
        ),
      ),
    );
  }
}
