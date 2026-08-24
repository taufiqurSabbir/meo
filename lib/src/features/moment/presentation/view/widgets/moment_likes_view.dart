import 'package:general/src/core/index.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_likes_bloc/moment_likes_bloc_state.dart';

import '../../bloc/moment_likes_bloc/get_moment_likes_event.dart';
import '../../bloc/moment_likes_bloc/moment_likes_bloc_bloc.dart';

class MomentLikesView extends StatelessWidget {
  const MomentLikesView({
    super.key,
    required this.momentId,
  });

  final int momentId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetMomentLikesBloc, GetMomentLikesState>(
      bloc: di<GetMomentLikesBloc>(),
      builder: (context, state) {
        if (state.momentLikes.isNotEmpty) {
          return HandlingDataWidget(
            reqState: state.reqState,
            title: StringManager.noMomentsFound.tr(),
            subTitle: StringManager.noMomentsFoundSubTitle.tr(),
            onTap: () {
              di<GetMomentLikesBloc>().add(GetMomentLikesEvent(
                  momentId: momentId.toString(), page: "1"));
            },
            child: ListView.builder(
              itemCount: state.momentLikes.length,
              controller: state.scrollControllerLikes,
              shrinkWrap: true,
              padding: context.paddingSymmetric(vertical: 10),
              itemBuilder: (context, index) {
                return Container(
                  padding:
                      context.paddingSymmetric(horizontal: 10, vertical: 10),
                  margin: context.paddingSymmetric(horizontal: 5, vertical: 3),
                  decoration: BoxDecoration(
                    color: ColorManager.white,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      Methods().userProfileNavigator(
                        context: context,
                        userId: '${state.momentLikes[index].userId}',
                      );
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        UserImage(
                          image: state.momentLikes[index].userImage,
                          imageSize: 45.w,
                          boxFit: BoxFit.fill,
                        ),
                        10.wBox,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.momentLikes[index].userName,
                                style: context.bodySmall
                                    .colorExt(ColorManager.greyTextColor)
                                    .size(14),
                              ),
                              5.hBox,
                              TextWidget(
                                "${StringManager.liked.tr()} ${Methods.timeAgo(DateTime.parse(state.momentLikes[index].createdAt).toLocal())}",
                                style: context.bodyLarge
                                    .colorExt(ColorManager.blackColor)
                                    .size(14),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        } else {
          return Center(
            child: Text(
              StringManager.noLikesFound.tr(),
              style: context.bodyLarge
                  .colorExt(ColorManager.blackColor)
                  .w500
                  .size(14),
            ),
          );
        }
      },
    );
  }
}
