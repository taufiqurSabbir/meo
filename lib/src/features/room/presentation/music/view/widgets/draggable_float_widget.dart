part of '../component/music_widget.dart';

class CustmDraggableFloatWidget extends StatelessWidget {
  const CustmDraggableFloatWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableFloatWidget(
      config: DraggableFloatWidgetBaseConfig(
        initPositionYInTop: false,
        initPositionYMarginBorder: ScreenUtil().screenHeight - 300,
        borderTopContainTopBar: true,
        borderBottom: 30,
      ),
      onTap: () {
        if (di<MusicAudioBloc>().state.isIPlayerMedia) {
          bottomDailog(
            context: context,
            widget: MusicPage(
              ownerId: RoomData.instance.room.ownerId.toString(),
            ),
          );
        }
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: 30.radius,
            child: RippleAnimation(
              repeat: true,
              color: ColorManager.gold,
              minRadius: 30,
              ripplesCount: 6,
              size: Size(60.w, 60.h),
              child: RotationTransition(
                 turns: RoomData.instance.controllerMusice ??
                    const AlwaysStoppedAnimation(0),
                child: Container(
                  height: 70.h,
                  width: 70.w,
                  decoration: BoxDecoration(
                    color: ColorManager.transparent,
                    borderRadius: 70.radius,
                    image: DecorationImage(
                      fit: BoxFit.fitWidth,
                      image: AssetImage(
                        AssetsManager.music,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (di<MusicAudioBloc>().state.isIPlayerMedia)
            GestureDetector(
              onTap: () {
                di<MusicAudioBloc>().add(const DestroyMusicAudioListEvent());
              },
              child: Container(
                decoration: BoxDecoration(
                    color: ColorManager.black.withValues(alpha: (0.5)),
                    borderRadius: 20.radius),
                padding: context.paddingAll(4),
                child: Icon(
                  CupertinoIcons.clear,
                  color: Colors.white,
                  size: 14.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
