part of 'package:general/src/features/agency/presentation/create_agency/view/create_agency_screen.dart';

// class _ListViewOfUsersBody extends StatelessWidget {
//   const _ListViewOfUsersBody({required this.data, required this.uuid});
//
//   final SearchModel? data;
//   final TextEditingController uuid;
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       shrinkWrap: true,
//       padding: context.paddingSymmetric(
//         vertical: 20.h,
//       ),
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: data?.users.length??0,
//       itemBuilder: (context, index) {
//         return _ListTileSingleUserBody(
//           singleUser: data?.users[index],
//           uuid: uuid,
//         );
//       },
//     );
//   }
// }
//
// class _ListTileSingleUserBody extends StatelessWidget {
//   const _ListTileSingleUserBody({this.singleUser, required this.uuid});
//
//   final UserEntity? singleUser;
//   final TextEditingController uuid;
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       child: ListTile(
//         onTap: () => uuid.text = '${singleUser?.uuid}',
//         contentPadding: context.paddingSymmetric(
//           horizontal: 15.w,
//           vertical: 0.0,
//         ),
//         title: ConstrainedBox(
//           constraints: BoxConstraints(
//             minWidth: 100.w,
//             maxWidth: 150.w,
//           ),
//           child: TextWidget(
//             singleUser?.name ?? " ",
//             style: TextStyle(
//               fontSize: 16.sp,
//             ),
//           ),
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             TextWidget(
//               'ID: ${singleUser?.uuid.toString()}',
//               style: Theme.of(context).textTheme.labelMedium!.copyWith(
//                     fontSize: 12.sp,
//                   ),
//             ),
//             20.hBox,
//             Row(
//               children: [
//                 MaleFemaleIcon(
//                   height: 20.h,
//                   maleOrFeamle: singleUser?.profile?.gender,
//                   age: singleUser?.profile?.age,
//                 ),
//                 10.wBox,
//                 LevelContainer(
//                   level: singleUser?.level?.senderLevel ?? 0,
//                   // boxFit: BoxFit.fill,
//                   // width: 35.w,
//                   // height: 20.h,
//                   image: singleUser?.level?.senderImage ?? '',
//                 ),
//                 10.wBox,
//                 LevelContainer(
//                   level: singleUser?.level?.reciverLevel ?? 0,
//                   // boxFit: BoxFit.fill,
//                   // width: 35.w,
//                   // height: 20.h,
//                   image: singleUser?.level?.receiverImage ?? '',
//                 ),
//               ],
//             ),
//           ],
//         ),
//         leading: ImageViewWidget(
//           height: 50.h,
//           width: 50.w,
//           url: singleUser?.profile?.image ?? "",
//           shape: BoxShape.circle,
//           boxFit: BoxFit.cover,
//         ),
//       ),
//     );
//   }
// }
