import 'package:general/src/core/index.dart';

class FFLFInfoBody extends StatelessWidget {
  const FFLFInfoBody({
    super.key,
    required this.onTap,
    required this.count,
    required this.title,
    required this.isMyProfile,
    this.textColor,
  });
  final VoidCallback onTap;
  final bool isMyProfile;
  final String count, title;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isMyProfile ? onTap : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
            bloc: di<FetchUserDataBloc>(),
            builder: (context, state) {
              return CounterWidget(
                topPadding: -10.h,
                rightPadding: -17.w,
                padding: 4,
                fontSize: 10.sp,
                isMyProfile: isMyProfile,
                count: title == StringManager.add.tr()
                    ? (state.userEntity?.unreadCounterEntity?.followeds
                            .toString() ??
                        '0')
                    : title == StringManager.followers.tr()
                        ? (state.userEntity?.unreadCounterEntity?.followers
                                .toString() ??
                            '0')
                        : title == StringManager.friends.tr()
                            ? (state.userEntity?.unreadCounterEntity?.friend
                                    .toString() ??
                                '0')
                            : (state.userEntity?.unreadCounterEntity?.visitor
                                    .toString() ??
                                '0'),
                child: TextWidget(
                  count,
                  style: context.bodyMedium
                      .size(16)
                      .bold
                      .colorExt( textColor !=null ? ColorManager.textTabBar : ColorManager.blackColor),
                ),
              );
            },
          ),
          TextWidget(
            title,
            style: context.bodyMedium
                .size(14)
                .w500
                .colorExt( textColor ?? ColorManager.greyTextColor),
          ),
        ],
      ),
    );
  }
}
