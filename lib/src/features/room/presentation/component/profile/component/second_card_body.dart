import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/widgets/reversible_auto_scroll_list_widget.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/room/presentation/component/profile/widgets/row_item_widget.dart';
import '../../../../data/model/user_in_room_model.dart';
import '../bloc/extra_data_profile_bloc.dart';

class SecondCardRoomProfileBody extends StatelessWidget {
  const SecondCardRoomProfileBody({super.key, required this.userData});

  final UserInRoomModel userData;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FetchExtraDataBloc, FetchExtraDataStates>(
      bloc: di<FetchExtraDataBloc>(),
      builder: (context, state) {
        return Column(
          children: [
            InkWell(
              radius: 10,
              onTap: () {
                context.popRoute();
                Methods().userProfileNavigator(
                  context: context,
                  user_: const UserEntity(),
                  userId: userData.id.toString(),
                );
              },
              child: RowItemWidget(
                title: StringManager.cpRelationship,
                widget: (state.extraProfileData?.cp?.user?.image ?? '')
                        .isNotEmpty
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          Row(
                            children: [
                              ImageViewWidget(
                                  height: 50.h,
                                  width: 50.h,
                                  shape: BoxShape.circle,
                                  url: userData.image ?? ''),
                              8.wBox,
                              ImageViewWidget(
                                  height: 50.h,
                                  width: 50.h,
                                  shape: BoxShape.circle,
                                  url:
                                      state.extraProfileData?.cp?.user?.image ??
                                          ""),
                            ],
                          ),
                          Image.asset(
                            AssetsManager.heartCpProfile,
                            height: 30.h,
                            width: 30.h,
                          ),
                        ],
                      )
                    : ImageViewWidget(
                        height: 50.h,
                        width: 50.h,
                        shape: BoxShape.circle,
                        url: userData.image ?? ''),
              ),
            ),
            5.hBox,
            InkWell(
              radius: 10,
              onTap: () {
                context.popRoute();
                Methods().userProfileNavigator(
                  context: context,
                  user_: const UserEntity(),
                  userId: userData.id.toString(),
                );
              },
              child: RowItemWidget(
                title: StringManager.medals,
                widget: (state.extraProfileData?.achievementImages ?? [])
                        .isNotEmpty
                    ? Padding(
                        padding: context.paddingSymmetric(vertical: 10),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 180.w,
                            maxHeight: 35.h,
                            minHeight: 35.h,
                          ),
                          child: ReversibleAutoScrollListWidget<String>(
                            items:
                                state.extraProfileData?.achievementImages ?? [],
                            size: 35,
                          ),
                        ),
                      )
                    : const SizedBox(
                        height: 0,
                      ),
              ),
            ),
            5.hBox,
            InkWell(
              radius: 10,
              onTap: () {
                context.popRoute();
                Methods().userProfileNavigator(
                  context: context,
                  user_: const UserEntity(),
                  userId: userData.id.toString(),
                );
              },
              child: RowItemWidget(
                title: StringManager.gift,
                widget: (state.extraProfileData?.gifts ?? []).isNotEmpty
                    ? Padding(
                        padding: context.paddingSymmetric(vertical: 10),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 180.w,
                            maxHeight: 35.h,
                            minHeight: 35.h,
                          ),
                          child: ReversibleAutoScrollListWidget<String>(
                            items: state.extraProfileData?.gifts
                                    ?.map((item) => item.data.img)
                                    .toList() ??
                                [],
                            size: 35,
                          ),
                        ),
                      )
                    : const SizedBox(
                        height: 0,
                      ),
              ),
            ),
            5.hBox,
            InkWell(
              radius: 10,
              onTap: () {
                if (state.extraProfileData?.familyData != null &&
                    state.extraProfileData?.familyData!.id != 0) {
                  Navigator.pushNamed(context, Routes.familyScreen,
                      arguments: '${state.extraProfileData?.familyData?.id}');
                } else {
                  context.pushNamedRoute(Routes.familyRankPage);
                }
              },
              child: RowItemWidget(
                title: StringManager.family,
                widget: TextWidget(
                  state.extraProfileData?.familyData != null
                      ? state.extraProfileData?.familyData?.name ?? ''
                      : StringManager.noFamily.tr(),
                  style: context.bodyMedium.bold.colorExt(ColorManager.grey),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
