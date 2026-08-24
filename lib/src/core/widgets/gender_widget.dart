
import '../index.dart';

class GenderWidget extends StatelessWidget {
  final int age;
  final int gender;
  const GenderWidget({super.key,required this.age,required this.gender});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 7.w,
        vertical: 1.h
      ),
      decoration: BoxDecoration(
        borderRadius: 12.radius,
        color: gender == 1
            ?Colors.blue
            :Colors.pink,
      ),
      child: Row(
        children: [

          Icon(
            gender == 1
                ?Icons.male
                : Icons.female,
            color:ColorManager.white,
            size: 12.r,
          ),
           1.wBox,
           TextWidget(age.toString(), style:  context.bodyMedium.size(9).colorExt( ColorManager.whiteColor),
           ),
        ],
      ),
    );
  }
}
