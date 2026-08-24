import 'dart:io';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/services/dynamic_link_handler.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/cache/cache_alpha_widget.dart';
import 'package:general/src/core/widgets/cache/cache_vap_widget.dart';
import 'package:general/src/core/widgets/cache/cache_video_widget.dart';
import 'package:general/src/core/widgets/dotted_container.dart';
import 'package:general/src/core/widgets/gender_widget.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/agency/presentation/charge_agency/view/component/info_charge_agency/bloc/manager_get_charge_agency_info/get_charge_agency_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/manager_show_agency/show_agency_bloc.dart';
import 'package:general/src/features/agency/presentation/search_agency_screen/view/show_hosts_agency.dart';
import 'package:general/src/features/agency/presentation/search_agency_screen/view/show_shipping_agency.dart';
import 'package:general/src/features/auth/presentation/add_information/bloc/add_information_bloc.dart';
import 'package:general/src/features/chats/presentation/chats/bloc/manager_get_users_chat/get_users_chat_bloc.dart';
import 'package:general/src/features/cp/presentation/cp_store/bloc/cp_profile_bloc/cp_profile_bloc.dart';
import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_event.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_state.dart';
import 'package:general/src/features/profile/presentation/medals/bloc/badge_bloc/badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_badge/user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_event.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_state.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/add_or_delete_block/add_or_delete_block_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/add_or_delete_block/add_or_delete_block_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/feed_back/feed_back_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/feed_back/feed_back_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/feed_back/feed_back_state.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_intro_bloc/get_user_intro_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_intro_bloc/get_user_intro_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_rooms/get_user_rooms_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_rooms/get_user_rooms_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_rooms/get_user_rooms_state.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_support/get_user_support_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_support/get_user_support_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/gift_history_bloc/gift_history_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/gift_history_bloc/gift_history_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/user_report_bloc/user_report_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/user_report_bloc/user_report_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/user_report_bloc/user_report_state.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/agency_family_card.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/badges_widget.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/first_card_body.dart';
import 'package:general/src/features/profile/presentation/profile/view/widgets/f_f_f_body.dart';
import 'package:general/src/features/room/presentation/component/widgets/pip_widget.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../../../core/widgets/level_container.dart';
import '../../../../../../auth/domain/entities/user_entity.dart';
import '../../../../../../home/presentation/search_screen/bloc/search_manager/search_bloc.dart';
import '../../../../../../home/presentation/search_screen/bloc/search_manager/search_events.dart';
import '../../../../../../moment/moment.dart';
import '../../components/last_time_body.dart';
import 'widget/user_images_carousel.dart';

part 'component/build_profile_tab.dart';

part 'component/button_follow_unfollow.dart';

part 'component/pick_image_body.dart';

part 'component/report_dialog_for_users.dart';

part 'widget/fff_widget.dart';

part 'widget/problem_type_body.dart';

part 'widget/row_vip.dart';

part 'widget/second_card_body.dart';

part 'widget/sliver_app_bar.dart';

part 'widget/supportive_family_widget.dart';
part 'widget/tab_bar_body.dart';
part 'widget/show_profile_entro_widget.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    super.key,
    this.data_,
    this.userId,
    this.comesFromRoom,
  });

  final UserEntity? data_;
  final String? userId;
  final bool? comesFromRoom;

  static String curentUserId = '';

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with TickerProviderStateMixin {
  bool isMyProfile = true;
  late ScrollController _scrollController;
  late final TabController _controller;
  late final TabController _giftsController;
  late final GiftHistoryBloc giftHistoryBloc;
  late final FetchUserDataBloc fetchUserDataBloc;
  late final UserBadgesBloc userBadgesBloc;
  late final GetSupporterBloc getSupporterBloc;
  late final GetUserIntroBloc getUserIntroBloc;
  late final MomentBloc momentBloc;
  late final CpProfileBloc cpProfileBloc;
  late final GetBadgesBloc getBadgesBloc;
  late final GetReelsBloc getReelsBloc;
  late final GetUserRoomsBloc getUserRoomsBloc;
  late final GetUserBadgesBloc getUserBadgesBloc;

  @override
  void initState() {
    super.initState();
    getReelsBloc = di<GetReelsBloc>(instanceName: 'registerFactory');
    getUserRoomsBloc = di<GetUserRoomsBloc>(instanceName: 'registerFactory');
    giftHistoryBloc = di<GiftHistoryBloc>(instanceName: 'registerFactory');
    fetchUserDataBloc = di<FetchUserDataBloc>(instanceName: 'registerFactory');
    userBadgesBloc = di<UserBadgesBloc>(instanceName: 'registerFactory');
    getUserIntroBloc = di<GetUserIntroBloc>(instanceName: 'registerFactory');
    getSupporterBloc = di<GetSupporterBloc>(instanceName: 'registerFactory');
    getBadgesBloc = di<GetBadgesBloc>(instanceName: 'registerFactory');
    momentBloc = di<MomentBloc>(instanceName: 'registerFactory');
    cpProfileBloc = di<CpProfileBloc>(instanceName: 'registerFactory');
    getUserBadgesBloc = di<GetUserBadgesBloc>(instanceName: 'registerFactory');
    fetchUserDataBloc.add(ResetShowTitleEvent());

    if (widget.userId == null) {
      isMyProfile = true;
      if (widget.data_?.id != null) {
        userBadgesBloc.add(GetUserBadges(id: '${widget.data_?.id}'));
        getUserBadgesBloc.add(GetUserBadgesData(id: widget.data_?.id ?? 0));
        getSupporterBloc
            .add(GetUserSupporterEvent(userId: '${widget.data_?.id}'));
        getBadgesBloc.add(GetMyAllBadges(id: '${widget.data_?.id}'));
        giftHistoryBloc.add(GetGiftHistory(id: '${widget.data_?.id}'));
        getUserIntroBloc.add(GetUserIntro(id: '${widget.data_?.id}'));
        cpProfileBloc
            .add(GetCpProfileEvents(userId: widget.data_?.id.toString() ?? ''));
      }
    } else if (widget.userId != null) {
      isMyProfile = false;
      UserProfileScreen.curentUserId = widget.userId ?? '';
      fetchUserDataBloc
          .add(FetchUserEvent(userId: '${widget.userId}', isVisit: true));
      userBadgesBloc.add(GetUserBadges(id: '${widget.userId}'));
      getUserBadgesBloc
          .add(GetUserBadgesData(id: int.parse(widget.userId ?? "0")));
      getSupporterBloc.add(GetUserSupporterEvent(userId: '${widget.userId}'));
      getBadgesBloc.add(GetMyAllBadges(id: widget.userId));
      giftHistoryBloc.add(GetGiftHistory(id: '${widget.userId}'));
      getUserIntroBloc.add(GetUserIntro(id: '${widget.userId}'));
      cpProfileBloc
          .add(GetCpProfileEvents(userId: widget.userId?.toString() ?? ''));
      getUserRoomsBloc.add(GetUserRooms(id: int.parse(widget.userId ?? "")));
    }
    _controller = TabController(
        length: ConstantsManager.isReelsVisible ? 3 : 2, vsync: this);

    _giftsController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();

    _controller.addListener(() {
      if (_controller.index == 1) {
        if (momentBloc.state.myMoments.isEmpty) {
          momentBloc.add(
            FetchMyMomentData(
              type: '1',
              userId: widget.userId == null
                  ? widget.data_?.id.toString() ?? ''
                  : widget.userId.toString(),
            ),
          );
        }
      } else if (_controller.index == 2) {
        if (getReelsBloc.state.myReelsList.isEmpty) {
          getReelsBloc.add(
            GetMyReels(
              userId: widget.userId == null
                  ? widget.data_?.id.toString() ?? ''
                  : widget.userId.toString(),
            ),
          );
        }
      }
    });
    momentBloc.add(AddListenerMyMomentEvent(
        userID: widget.userId == null
            ? widget.data_?.id.toString() ?? ''
            : widget.userId.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final normalPage = PopScope(
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {}
      },
      child: BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
        bloc: isMyProfile == true ? di<FetchUserDataBloc>() : fetchUserDataBloc,
        builder: (context, state) {
          final reqState =
              isMyProfile == true ? state.reqState : state.reqStateUser;

          return BlocListener<GetReelsBloc, GetReelsState>(
            bloc: di<GetReelsBloc>(),
            listener: (context, state) {
              if (state.deleteReelsState == RequestState.loaded ||
                  state.updateReelsState == RequestState.loaded) {
                Methods.showToast(context, message: state.myReelMessage);
              } else if (state.deleteReelsState == RequestState.error ||
                  state.updateReelsState == RequestState.error) {
                Methods.showToast(context,
                    message: state.myReelMessage, isError: true);
              } else if (state.deleteReelsState == RequestState.loading ||
                  state.updateReelsState == RequestState.loading) {
                Methods.showToast(context, isLoading: true);
              }
            },
            child: Stack(
              children: [
                Scaffold(
                  backgroundColor: ColorManager.white,
                  body: HandlingDataWidget(
                    reqState: reqState,
                    isBlock: StringManager.thisUser.tr() + state.message,
                    title: "",
                    subTitle: "",
                    child: NestedScrollView(
                      controller: _scrollController,
                      floatHeaderSlivers: false,
                      physics: const AlwaysScrollableScrollPhysics(),
                      headerSliverBuilder: (BuildContext context, bool _) {
                        return [
                          _AppBarBody(
                            bloc: isMyProfile == true
                                ? di<FetchUserDataBloc>()
                                : fetchUserDataBloc,
                            showTitle: state.showTitle,
                            isMyProfile: isMyProfile,
                            data_: isMyProfile
                                ? widget.data_
                                : state.otherUserEntity,
                            cpProfileBloc: cpProfileBloc,
                            userBadgesBloc: userBadgesBloc,
                            getUserBadgesBloc: getUserBadgesBloc,
                            getUserRoomsBloc: getUserRoomsBloc,
                            comesFromRoom: widget.comesFromRoom ?? false,
                          ),
                          SliverToBoxAdapter(child: 15.hBox),
                          SliverToBoxAdapter(
                            child: SecondCardBody(
                              getUserBadgesBloc: getUserBadgesBloc,
                              fetchUserDataBloc: fetchUserDataBloc,
                              isMyProfile: isMyProfile,
                              data_: isMyProfile
                                  ? widget.data_
                                  : state.otherUserEntity,
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: _TabBarBody(
                              controller: _controller,
                              isMyProfile: isMyProfile,
                            ),
                          ),
                        ];
                      },
                      body: Column(
                        children: [
                          Expanded(
                            child: TabViewBody(
                              getReelsBloc: getReelsBloc,
                              giftsController: _giftsController,
                              controller: _controller,
                              isMyProfile: isMyProfile,
                              giftHistoryBloc: giftHistoryBloc,
                              getSupporterBloc: getSupporterBloc,
                              getBadgesBloc: getBadgesBloc,
                              getUserIntroBloc: getUserIntroBloc,
                              cpProfileBloc: cpProfileBloc,
                              momentBloc: momentBloc,
                              data_: isMyProfile
                                  ? widget.data_
                                  : state.otherUserEntity,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  bottomNavigationBar:
                      (isMyProfile == false && reqState.isLoaded)
                          ? ButtonFollowUnfollow(
                              userEntity: state.otherUserEntity,
                            )
                          : null,
                ),
                if (isMyProfile == false &&
                    reqState.isLoaded &&
                    (state.otherUserEntity?.introType ?? '') != '' &&
                    (state.otherUserEntity?.intro ?? '') != '')
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ShowProfileEntroWidget(
                        userIntroUrl: state.otherUserEntity?.intro ?? '',
                        userIntType: state.otherUserEntity?.introType ?? '',
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );

    if (Platform.isAndroid) {
      return PipWidget(
        normalPage: normalPage,
      );
    } else {
      return normalPage;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _giftsController.dispose();
    _controller.dispose();
    UserProfileScreen.curentUserId = "";
    di<MomentBloc>().add(
      RemoveListenerMyMomentEvent(
        userID: widget.userId == null
            ? widget.data_?.id.toString() ?? ''
            : widget.userId.toString(),
      ),
    );

    super.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty('giftHistoryBloc', giftHistoryBloc));
  }
}
