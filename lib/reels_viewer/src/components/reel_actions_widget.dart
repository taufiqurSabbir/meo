part of 'package:general/reels_viewer/src/reels_viewer.dart';

class _ReelActionsWidget extends StatelessWidget {
  const _ReelActionsWidget({
    required this.reelsEntity,
    required this.onLike,
    required this.onClickShare,
    required this.onClickComment,
    required this.onUserTap,
    required this.onTapFollow,
  });

  final ReelsEntity reelsEntity;
  final void Function()? onLike;
  final void Function()? onClickShare;
  final void Function()? onClickComment;
  final void Function()? onUserTap;
  final void Function()? onTapFollow;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
            padding: context.paddingOnly(end: 10),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                GestureDetector(
                  onTap: onUserTap ?? () {},
                  onDoubleTap: onUserTap ?? () {},
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    margin: context.paddingSymmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border:
                          Border.all(color: ColorManager.offWhite, width: 1),
                      borderRadius: BorderRadius.circular((70.w) / 2),
                    ),
                    child: ClipRRect(
                      borderRadius: ((70.w) / 2).radius,
                      child: SizedBox(
                        width: 40.w,
                        height: 40.w,
                        child: ImageViewWidget(
                          url: reelsEntity.user?.profileUrl ?? '',
                          boxFit: BoxFit.cover,
                          width: 40.w,
                          height: 40.w,
                        ),
                      ),
                    ),
                  ),
                ),
                if (reelsEntity.user?.isFollow != true)
                  GestureDetector(
                    onTap: onTapFollow ?? () {},
                    onDoubleTap: onTapFollow ?? () {},
                    child: CircleAvatar(
                      backgroundColor: ColorManager.redIndicator,
                      radius: 10.w,
                      child: Icon(
                        Icons.add,
                        color: ColorManager.offWhite,
                        size: 15.w,
                      ),
                    ),
                  )
              ],
            )),
        20.hBox,
        _ReelsActionWidget(
          onTap: onLike ?? () {},
          image:
              // (reelsEntity.isLiked == true) ?
              AssetsManager.reelsLiked,
          // : AssetsManager.reelsLike,
          color: (reelsEntity.isLiked == true)
              ? ColorManager.redIndicator
              : ColorManager.offWhite,
          size: 28,
        ),
        _CountWidget(count: reelsEntity.likeCount ?? 0),
        10.hBox,
        _ReelsActionWidget(
          onTap: onClickComment ?? () {},
          image: AssetsManager.reelsChat,
          color: ColorManager.offWhite,
          size: 38,
        ),
        _CountWidget(count: reelsEntity.commentCount ?? 0),
        10.hBox,
        _ReelsActionWidget(
          onTap: onClickShare ?? () {},
          image: AssetsManager.reelsSend,
          color: ColorManager.offWhite,
          size: 30,
        ),
        _CountWidget(count: reelsEntity.sendCount ?? 0),
        10.hBox,
        // const _MoreOptionsWidget(),
      ],
    );
  }
}
