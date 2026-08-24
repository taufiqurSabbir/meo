 import '../../../../../core/index.dart';
//
class MallScreenEntry extends StatelessWidget {
  const MallScreenEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: ColorManager.white,
//       appBar: const AppBarWidget(
//         title: StringManager.mall,
//         backgroundColor: ColorManager.white,
//       ),
//       body: Padding(
//         padding: context.paddingOnly(
//           top: 25,
//           end: 20,
//           start: 20,
//           bottom: 40,
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 iconWithText(
//                     onTap: () {
//                       Navigator.pushNamed(context, Routes.mallScreen,
//                           arguments: 0);
//                     },
//                     context: context,
//                     icon: AssetsManager.frameIcon,
//                     titel: StringManager.frames.tr()),
//                 iconWithText(
//                     context: context,
//                     icon: AssetsManager.bubbleIcon,
//                     titel: StringManager.bubble.tr(),
//                     onTap: () {
//                       Navigator.pushNamed(context, Routes.mallScreen,
//                           arguments: 1);
//                     }),
//                 iconWithText(
//                     context: context,
//                     icon: AssetsManager.entryIcon,
//                     titel: StringManager.entries.tr(),
//                     onTap: () {
//                       Navigator.pushNamed(context, Routes.mallScreen,
//                           arguments: 2);
//                     }),
//               ],
//             ),
//             50.hBox,
//             TextWidget(
//               StringManager.recommend.tr(),
//               style: Theme.of(context)
//                   .textTheme
//                   .bodyLarge
//                   ?.copyWith(fontWeight: FontWeight.w600),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// Widget iconWithText(
//     {String? titel,
//     String? icon,
//     BuildContext? context,
//     void Function()? onTap}) {
//   return InkWell(
//     onTap: () {
//       onTap!();
//     },
//     child: Column(
//       children: [
//         SizedBox(
//             width: 50.w,
//             height: 50.h,
//             child: Image.asset(
//               icon!,
//               fit: BoxFit.cover,
//             )),
//         10.hBox,
//         Text(
//           titel!,
//           style: Theme.of(context!).textTheme.bodyMedium,
//         )
//       ],
//     ),
//   );
// }
