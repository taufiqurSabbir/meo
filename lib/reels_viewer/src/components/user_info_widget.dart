part of 'package:general/reels_viewer/src/reels_viewer.dart';

class _ReelUserInfo extends StatelessWidget {
  const _ReelUserInfo({
    required this.reelsEntity,
    required this.onUserTap,
    required this.onTapFollow,
    required this.height,
    required this.readMore,
  });

  final ReelsEntity reelsEntity;
  final double height;
  final bool readMore;
  final void Function()? onUserTap;
  final void Function()? onTapFollow;

  @override
  Widget build(BuildContext context) {
    return reelsEntity.user != null
        ? GestureDetector(
            onTap: () {
              di<GetReelsBloc>().add(const ToggleReadMoreEvent());
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row(
                //   children: [
                //     InkWell(
                //       onTap: onUserTap ?? () {},
                //       child: UserImage(
                //         image: reelsEntity.user?.profileUrl ?? '',
                //         imageSize: 35.w,
                //       ),
                //     ),
                //     10.wBox,
                //     Text(
                //       reelsEntity.user?.userName ?? "",
                //       style:
                //           context.bodyMedium.w400.colorExt(ColorManager.white),
                //     ),
                //     50.wBox,
                //     if (MyDataModel.getInstance().id  != reelsEntity.user?.id )
                //       GestureDetector(
                //         onTap: onTapFollow ?? () {},
                //         child: Container(
                //           height: 25,
                //           decoration: BoxDecoration(
                //               borderRadius: BorderRadius.circular(
                //                4,
                //               ),
                //               border: Border.all(color: ColorManager.white),
                //               color: ColorManager.transparent),
                //           child: Center(
                //             child:

                //             Padding(
                //               padding: context.paddingSymmetric(horizontal: 10),
                //               child: Text(
                //                 reelsEntity.user?.isFollow == false
                //                     ? StringManager.follow.tr()
                //                     : StringManager.following.tr(),
                //                 style: context.bodyMedium
                //                     .colorExt(ColorManager.white),
                //               ),
                //             ),
                //           ),
                //         ),
                //       )
                //   ],
                // ),

                Padding(
                  padding: context.paddingOnly(start: 10),
                  child: Text(
                    reelsEntity.user?.userName ?? "",
                    style: context.bodyMedium.size(15).bold.colorExt(ColorManager.whiteColor),
                  ),
                ),

                8.hBox,
                _ReelDescription(
                  height: height,
                  readMore: readMore,
                  reelsEntity: reelsEntity,
                ),
                10.hBox,
                // reelsEntity.musicName != null
                //     ? Visibility(
                //         visible: reelsEntity.musicName != null &&
                //             reelsEntity.musicName!.isNotEmpty,
                //         child: GestureDetector(
                //           onTap: () {},
                //           child: Container(
                //             margin: const EdgeInsets.only(left: 10),
                //             height: 25,
                //             decoration: BoxDecoration(
                //                 borderRadius: BorderRadius.circular(
                //                   10.0,
                //                 ),
                //                 color: ColorManager.black.withAlpha(100)),
                //             child: Center(
                //               child: Padding(
                //                 padding: context.paddingSymmetric(horizontal: 10),
                //                 child: Row(
                //                   crossAxisAlignment: CrossAxisAlignment.center,
                //                   children: [
                //                     const Icon(
                //                       Icons.music_note_rounded,
                //                       color: ColorManager.white,
                //                       size: 15,
                //                     ),
                //                     10.hBox,
                //                     Text(
                //                       reelsEntity.musicName ?? "",
                //                       style: context.bodyMedium
                //                           .size(14)
                //                           .colorExt(ColorManager.white),
                //                     ),
                //                   ],
                //                 ),
                //               ),
                //             ),
                //           ),
                //         ),
                //       )
                //     : const SizedBox()
              ],
            ),
          )
        : const SizedBox();
  }
}
