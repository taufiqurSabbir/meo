part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class FFFWidget extends StatelessWidget {
 final int numFFF;
 final String textFFF;
  const FFFWidget({super.key, required this.numFFF,required this.textFFF});

  @override
  Widget build(BuildContext context) {
    return  Column(
      children: [
        TextWidget('$numFFF',style: context.bodyMedium.bold.colorExt(
          ColorManager.white,
        ).copyWith(
            fontSize: 14.sp
        ),
        ),
        TextWidget(textFFF,style: context.bodyMedium.w500.colorExt(
          ColorManager.grayTextColor,
        ).copyWith(
          fontSize: 12.sp
        ),
        )
      ],
    );
  }
}
