import 'package:general/src/core/index.dart';

class AgeGenderWidget extends StatelessWidget {
  final int age;
  final String gender; // "male" or "female"

  const AgeGenderWidget({
    super.key,
    required this.age,
    required this.gender,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: context.paddingSymmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
          color: gender == StringManager.female.tr()
              ? Colors.pinkAccent
              : Colors.blueAccent,
          borderRadius: 20.radius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            gender == StringManager.female.tr() ? Icons.female : Icons.male,
            color: Colors.white,
            size: 15,
          ),
          2.wBox,
          Text(
            '$age',
            style:  context.bodyMedium.size(12).bold.colorExt(ColorManager.whiteColor,),
          ),
        ],
      ),
    );
  }
}

// class AgeGenderWidget extends StatelessWidget{
//   @override
//   Widget build(BuildContext context) {
//
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.blue, width: 2), // Blue border
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Icon(
//             gender == "male" ? Icons.male : Icons.female,
//             color: Colors.white,
//             size: 20,
//           ),
//           SizedBox(width: 4),
//           Text(
//             '$age',
//
//           ),
//         ],
//       ),
//     );
//
//
//   }
//
// }
