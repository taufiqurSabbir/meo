
import 'package:general/src/core/index.dart';

class CardFamilyMemberWidget extends StatelessWidget {
  final String name;
  final String? type;
  final String image;
  final String frame;
  final int? userId;
  final int? familyId;
  final int? ownerId;
  final int? familyStatus;
  final bool? isShowOptions;
  final bool amIOwner;
  final bool amIAdmin;

  const CardFamilyMemberWidget({
    required this.image,
    required this.name,
    this.type,
    super.key,
    required this.frame,
    this.familyStatus,
    this.isShowOptions = false,
    this.userId,
    this.ownerId,
    this.familyId,
    required this.amIOwner,
    required this.amIAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final bool amITheOwner = (amIOwner);
    final bool amIAnAdmin = (amIAdmin);

    final bool isMyFamily = MyDataModel
        .getInstance()
        .familyId == familyId;



    return GestureDetector(
      onLongPress: () {
        if (isMyFamily && !amITheOwner) {
          Methods.showCupertinoActionPicker(
              familyId: (familyId ?? 0).toString(),
              userId: (userId ?? 0).toString(),
              context: context,
              familyStatus: familyStatus ?? -1,
              amIAnAdmin: amIAnAdmin,
              amITheOwner: amITheOwner

          );
        }
      },
      child: Padding(
        padding: context.paddingSymmetric(horizontal: 5),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox(
              child: UserImage(
                image: image,
                imageSize: 60.w,
                frameSize: 60.w,
                border: Border.all(color: ColorManager.primary, width: 2), // Customize border color and width

                //frame: AssetsManager.gradientCircle,
                isAsset: true,
                borderRadius: 50.radius,
              ),
            ),
            if (type != '')
              Positioned(
                bottom: -10,
                child: Container(
                  padding: context.paddingAll(2),
                  // width: 35.w,
                  // height: 15.h,
                  decoration: BoxDecoration(
                      color: ColorManager.primary, borderRadius: 4.radius),
                  child: Center(
                    child: TextWidget(
                      type!,
                      style: context.bodySmall
                          .copyWith(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // void _showPopupMenu(BuildContext context, bool amITheOwner, bool amIAnAdmin) {
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(15),
  //           side: const BorderSide(color: ColorManager.black),
  //         ),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             if (!amITheOwner) ...{
  //               (familyStatus == 0)
  //                   ? _popupItemWidget(
  //                 context,
  //                 title: StringManager.removeAdmin.tr(),
  //                 onTap: () {
  //                   di<ChangeUserTypeBloc>().add(ChangeUserTypeEvent(
  //                     userId: userId.toString(),
  //                     type: '0',
  //                     familyId: familyId.toString(),
  //                   ));
  //                   Navigator.pop(
  //                       context); // Close the dialog after action
  //                 },
  //               )
  //                   : _popupItemWidget(
  //                 context,
  //                 title: StringManager.addAdmin.tr(),
  //                 onTap: () {
  //                   di<ChangeUserTypeBloc>().add(ChangeUserTypeEvent(
  //                     userId: userId.toString(),
  //                     type: '1',
  //                     familyId: familyId.toString(),
  //                   ));
  //                   Navigator.pop(
  //                       context); // Close the dialog after action
  //                 },
  //               ),
  //               _popupItemWidget(
  //                 context,
  //                 title: StringManager.deleteMember.tr(),
  //                 onTap: () {
  //                   di<FamilyRemoveUserBloc>().add(RemoverFamilyUser(
  //                     uId: userId.toString(),
  //                     familyId: familyId.toString(),
  //                   ));
  //                   Navigator.pop(context); // Close the dialog after action
  //                 },
  //               )
  //             } else
  //               if (!amIAnAdmin) ...{
  //                 _popupItemWidget(
  //                   context,
  //                   title: StringManager.deleteMember.tr(),
  //                   onTap: () {
  //                     di<FamilyRemoveUserBloc>().add(RemoverFamilyUser(
  //                       uId: userId.toString(),
  //                       familyId: familyId.toString(),
  //                     ));
  //                     Navigator.pop(context); // Close the dialog after action
  //                   },
  //                 ),
  //               },
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _popupItemWidget(BuildContext context,
  //     {required String title, required VoidCallback onTap}) {
  //   return ListTile(
  //     title: Text(title,),
  //     onTap: onTap,
  //   );
  // }
}


// class CardFamilyMemberWidget extends StatelessWidget {
//   final String name;
//   final String? type;
//   final String image;
//   final String frame;
//   final int? userId;
//   final int? familyId;
//   final int? ownerId;
//   final int? familyStatus;
//   final bool? isShowOptions;
//
//   const CardFamilyMemberWidget({
//     required this.image,
//     required this.name,
//     this.type,
//     super.key,
//     required this.frame,
//     this.familyStatus,
//     this.isShowOptions = false,
//     this.userId,
//     this.ownerId,
//     this.familyId,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       // height: 110.h,
//       width: 100.w,
//       // constraints: BoxConstraints(
//       //   minWidth: 100.w,
//       // ),
//       margin: context.paddingSymmetric(horizontal: 10),
//       padding: context.paddingSymmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.black.withOpacity(0.6)),
//         color: Colors.black.withOpacity(0.1),
//         borderRadius: 10.radius,
//       ),
//       child: Stack(
//         children: [
//           Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               SizedBox(
//                 height: 40.w,
//                 width: 40.w,
//                 child: UserImage(
//                   image: image,
//                   imageSize: 40.w,
//
//                   // border: Border.all(color: ColorManager.primary),
//                   borderRadius: 50.radius,
//                 ),
//               ),
//               4.hBox,
//               SizedBox(
//                 width: 100.w,
//                 child: Center(
//                   child: TextWidget(
//                     name,
//                     style: context.bodySmall.colorExt(ColorManager.black),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ),
//               5.hBox,
//               Container(
//                 width: 40.w,
//                 height: 1,
//                 color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
//               ),
//               5.hBox,
//               type != null
//                   ? TextWidget(
//                       type ??
//                           (familyStatus == 0
//                               ? StringManager.member
//                               : StringManager.admin),
//                       style: context.bodySmall.colorExt(ColorManager.black),
//                     )
//                   : TextWidget(
//                       type ??
//                           (familyStatus == 0
//                               ? StringManager.member
//                               : StringManager.admin),
//                       style: context.bodySmall.colorExt(ColorManager.black),
//                     ),
//             ],
//           ),
//           userId != ownerId &&
//                   (MyDataModel.getInstance().familyId == familyId) == true
//               ? Align(
//                   alignment: AlignmentDirectional.topStart,
//                   child: UserSettings(
//                     familyId: familyId!,
//                     familyStatus: familyStatus ?? 0,
//                     userId: userId!,
//                   ),
//                 )
//               : const SizedBox(
//                   // width: 30.w,
//                   // height: 28.w,
//                   ),
//         ],
//       ),
//     );
//   }
// }
