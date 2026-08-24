import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_event.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_state.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';

class FollowButton extends StatelessWidget {
  final UserInRoomModel userData;

  const FollowButton({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowBloc, FollowState>(
      bloc: di<FollowBloc>(),
      listener: (context, state) {
        if (state is FollowSuccessState) {
          di<FetchUserDataBloc>()
              .add(FetchUserEvent(userId: '${userData.id}', isLoading: false));
        } else if (state is UnFollowSuccessState) {
          di<FetchUserDataBloc>()
              .add(FetchUserEvent(userId: '${userData.id}', isLoading: false));
        } else if (state is FollowLoadingState) {
          Methods.showToast(context, isLoading: true);
        }
      },
      child: BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
        bloc: di<FetchUserDataBloc>(),
        builder: (context, state) {
          switch (state.reqState) {
            case RequestState.loaded:
              return InkWell(
                onTap: () {
                  if (HomePage.isConnectToInternet) {
                    state.otherUserEntity?.isFollow ?? false
                        ? di<FollowBloc>().add(
                            UnFollowEvent(
                              userId: '${userData.id}',
                              relationType: RelationType.profile,
                            ),
                          )
                        : di<FollowBloc>().add(
                            FollowEvent(
                              userEntity: UserEntity(
                                id: userData.id,
                              ),
                              relationType: RelationType.profile,
                            ),
                          );
                  } else {
                    Methods.showToast(
                      context,
                      isError: true,
                      message: StringManager.unableToConnect.tr(),
                    );
                  }
                },
                child: Container(
                  padding: context.paddingSymmetric(
                    horizontal: 20.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: ColorManager.white,
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.4),
                    ),
                    borderRadius: 30.radius,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        state.otherUserEntity?.isFollow ?? false
                            ? CupertinoIcons.heart_fill
                            : CupertinoIcons.heart,
                        color: Colors.black,
                        size: 15.h,
                      ),
                      5.wBox,
                      TextWidget(
                        state.otherUserEntity?.isFollow ?? false
                            ? StringManager.following.tr()
                            : StringManager.follow.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.black,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            case RequestState.error:
              return const SizedBox();
            case RequestState.loading:
              return const LoadingWidget();
            case RequestState.idle:
              return const LoadingWidget();
            case RequestState.offline:
              return const SizedBox();
            case RequestState.empty:
              return const SizedBox();
            case RequestState.ban_user:
              // TODO: Handle this case.
              return const SizedBox();
          }
        },
      ),
    );
  }
}
