import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/upload_song/upload_song_bloc.dart';

class MusicTabBar extends StatelessWidget {
  final TabController controller;

  const MusicTabBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ScreenUtil().screenWidth,
      height: 70.h,
      child: Row(
        children: [
          10.wBox,
          SizedBox(
            width: ScreenUtil().screenWidth * 0.4,
            child: TabBar(
              overlayColor: WidgetStateColor.transparent,
              controller: controller,
              isScrollable: false,
              indicatorColor: ColorManager.primary,
              indicatorPadding: context.paddingZero(),
              dividerHeight: 0,
              labelStyle:
                  context.bodyMedium.w500.colorExt(ColorManager.primary),
              unselectedLabelStyle:
                  context.bodyMedium.colorExt(ColorManager.blackColor),
              labelPadding: EdgeInsets.zero,
              dividerColor: ColorManager.transparent,
              tabs: [
                Tab(text: StringManager.myMusic.tr()),
                Tab(text: StringManager.favorite.tr()),
              ],
            ),
          ),
          const Spacer(),
          BlocBuilder<UploadSongBloc, UploadSongState>(
            bloc: di<UploadSongBloc>(),
            builder: (context, state) {
              return Align(
                alignment: Alignment.center,
                child: ButtonWidget(
                  onPressed: () {
                    if (di<UploadSongBloc>().state.requestState.isLoading) {
                    } else {
                      di<UploadSongBloc>().add(PickSongEvent(context));
                    }
                  },
                  isLoading: di<UploadSongBloc>().state.requestState.isLoading,
                  title: StringManager.add,
                  titleColor: ColorManager.primary,
                  cLoadingColor: ColorManager.primary,
                  backgroundColor: ColorManager.transparent,
                  borderColor: ColorManager.primary,
                  isFittedBox: false,
                  padding: EdgeInsets.zero,
                  paddingButton: context.paddingAll(2),
                  fontSize: 12,
                  width: 60,
                  height: 30,
                ),
              );
            },
          ),
          10.wBox,
        ],
      ),
    );
  }
}
