import 'package:share_plus/share_plus.dart';
import 'package:general/reels_viewer/reels_viewer.dart';
import '../../../src/core/services/dynamic_link_handler.dart';
import '../../../src/features/home/presentation/search_screen/bloc/search_manager/search_bloc.dart';
import '../../../src/features/home/presentation/search_screen/bloc/search_manager/search_events.dart';

class ShareDialog extends StatelessWidget {
  const ShareDialog({
    super.key,
    required this.reelEntity,
  });
  final ReelsEntity reelEntity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150.h,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextWidget(
              StringManager.share.tr(),
              style: context.bodyMedium.bold
                  .size(20)
                  .colorExt(ColorManager.textTabBar),
            ),
            20.hBox,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [

                InkWell(
                  onTap: () {
                    if(di<SearchBloc>().state.reqState == RequestState.loaded){
                      di<SearchBloc>().add(const SearchEvent(
                          isFriend: true, page: '1', keyWord: ' ', loading: false));
                    }else{
                      di<SearchBloc>().add(const SearchEvent(
                        isFriend: true, page: '1', keyWord: ' '));
                    }
                    
                    Navigator.pushNamed(context, Routes.shareScreenInternal,
                        arguments: reelEntity);
                  },
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: ColorManager.primary,
                        child: ImageWidget(
                          image: AssetsManager.shareFriends,
                          height: 20.h,
                          width: 20.h,
                          color: ColorManager.white,
                        ),
                      ),
                      5.hBox,
                      Text(StringManager.friends.tr()),
                    ],
                  ),
                ),

                InkWell(
                  onTap: () async {
                    try {
                      final String dynamicLink = await DynamicLinkHandler
                          .instance
                          .createDynamicLink(reelEntity.id.toString(), 'reel');

                      await Share.share(
                        dynamicLink,
                        subject: StringManager.amazingReel.tr(),
                      );
                    } catch (error) {
                      Methods.showToast(
                        context,
                        message: StringManager.unableToShare.tr(),
                        isError: true,
                      );
                    }
                  },
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: ColorManager.primary,
                        child: ImageWidget(
                          image: AssetsManager.shareIcon,
                          height: 20.h,
                          width: 20.h,
                          color: ColorManager.white,
                        ),
                      ),
                      5.hBox,
                      Text(StringManager.more.tr()),
                    ],
                  ),
                ),

              ],
            ),
            10.hBox,
          ],
        ),
      ),
    );
  }
}
