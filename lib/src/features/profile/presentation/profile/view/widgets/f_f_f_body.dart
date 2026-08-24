import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_get_f_f_f/get_follower_or_following_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_get_f_f_f/get_follower_or_following_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/components/fff_info_body.dart';

class FFLFBody extends StatelessWidget {
  const FFLFBody({
    super.key,
    required this.data,
    this.horizontalP,
    this.verticalP,
    this.isMyProfile,
    this.textColor,
    this.dividerColor,
  });

  final UserEntity? data;
  final double? horizontalP;
  final double? verticalP;
  final bool? isMyProfile;
  final Color? textColor;
  final Color? dividerColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        FFLFInfoBody(
          textColor: textColor,
          isMyProfile: isMyProfile ?? false,
          count: '${data?.numberOfFollowings ?? "0"}',
          title: StringManager.following.tr(),
          onTap: () {
            Navigator.pushNamed(
              context,
              Routes.friendFollowing,
              arguments: 0,
            );
            di<FetchUserDataBloc>().add(const ReadCounterFollowingsEvent());
          },
        ),
        FFLFInfoBody(
          textColor: textColor,
          isMyProfile: isMyProfile ?? false,
          count: '${data?.numberOfFans ?? "0"}',
          title: StringManager.followers.tr(),
          onTap: () {
            Navigator.pushNamed(
              context,
              Routes.friendFollowing,
              arguments: 1,
            );
            di<FetchUserDataBloc>().add(const ReadCounterFollowersEvent());
          },
        ),

        // VerticalDivider(
        //   color: dividerColor??ColorManager.verticalDividerColor,
        //   thickness: 1.w,
        // ),
        FFLFInfoBody(
          textColor: textColor,
          isMyProfile: isMyProfile ?? false,
          count: '${data?.numberOfFriends ?? "0"}',
          title: StringManager.friends.tr(),
          onTap: () {
            Navigator.pushNamed(
              context,
              Routes.friendFollowing,
              arguments: 2,
            );
            di<FetchUserDataBloc>().add(const ReadCounterFriendsEvent());
          },
        ),
        // VerticalDivider(
        //   color: dividerColor??ColorManager.verticalDividerColor,
        //   thickness: 1.w,
        // ),
        if (isMyProfile ?? false)
          FFLFInfoBody(
            textColor: textColor,
            isMyProfile: isMyProfile ?? false,
            count: '${data?.profileVisitors ?? "0"}',
            title: StringManager.visitors.tr(),
            onTap: () {
              Navigator.pushNamed(
                context,
                Routes.friendFollowing,
                arguments: 3,
              );
              di<FetchUserDataBloc>().add(const ReadCounterVistorsEvent());
              if ((isMyProfile ?? false) &&
                  di<FetchUserDataBloc>()
                          .state
                          .userEntity
                          ?.unreadCounterEntity
                          ?.visitor !=
                      0) {
                di<GetFollowerOrFollowingBloc>()
                    .add(const GetVisitorsEvent(loading: true));
              }
            },
          )
      ],
    );
  }
}
