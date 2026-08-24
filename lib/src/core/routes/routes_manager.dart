import 'package:general/src/core/widgets/web_view_events.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/agency/presentation/charge_agency/view/component/recharg_coins/view/recharge_coins_screen.dart';
import 'package:general/src/features/agency/presentation/charge_agency/view/component/withdrawal_request_screen/view/withdrawal_request_screen.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/component/agency_manager_screen/view/componants/agency_memeber_charges_history_screen.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/component/agency_manager_screen/view/componants/details_hosts_agency.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/component/update_agency/view/update_host_agency_screen.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/widgets/agency_members_history.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/widgets/agency_setting_screen.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/domain/use_cases/change_phone_us.dart';
import 'package:general/src/features/auth/presentation/change_phone/bloc/change_number_bloc.dart';
import 'package:general/src/features/auth/presentation/change_phone/view/change_new_phone.dart';
import 'package:general/src/features/auth/presentation/country/country_page.dart';
import 'package:general/src/features/auth/presentation/forget_password_setting/reset_password/reset_password_bloc.dart';
import 'package:general/src/features/auth/presentation/forget_password_setting/view/new_password_page.dart';
import 'package:general/src/features/auth/presentation/intro/view/intro_page.dart';
import 'package:general/src/features/auth/presentation/on_boarding_screen.dart';
import 'package:general/src/features/auth/presentation/refresh/refresh_screen.dart';
import 'package:general/src/features/auth/presentation/splash/colors_bloc/colors_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/config_app/config_app_bloc.dart';
import 'package:general/src/features/auth/presentation/terms_and_condition/view/privacy_policy_page.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/chats/presentation/activity_message/view/activity_message_page.dart';
import 'package:general/src/features/chats/presentation/chats/view/chats_page.dart';
import 'package:general/src/features/chats/presentation/group_chat/view/group_chat.dart';
import 'package:general/src/features/cp/presentation/cp/view/cp_page.dart';
import 'package:general/src/features/cp/presentation/cp_rank/view/cp_rank.dart';
import 'package:general/src/features/cp/presentation/cp_store/view/cp_store_page.dart';
import 'package:general/src/features/family/family.dart';
import 'package:general/src/features/family/presentation/create_family/view/create_family_intro.dart';
import 'package:general/src/features/family/presentation/family_screen/view/components/delete_family.dart';
import 'package:general/src/features/games/presentation/games/view/games_page.dart';
import 'package:general/src/features/games/presentation/ranking/rank_screen.dart';
import 'package:general/src/features/home/data/model/my_rooms_model.dart';
import 'package:general/src/features/home/presentation/home/view/components/filter_room_page.dart';
import 'package:general/src/features/home/presentation/search_screen/view/search_screen.dart';
import 'package:general/src/features/mall_bag/mall_bag.dart';
import 'package:general/src/features/mall_bag/presentation/mall/view/mall_intro_page.dart';
import 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';
import 'package:general/src/features/moment/presentation/view/component/gift_list/gift_rank_screen.dart';
import 'package:general/src/features/moment/presentation/view/component/moment_content/moment_content_screen.dart';
import 'package:general/src/features/payment/presentation/view/coins_screen.dart';
import 'package:general/src/features/profile/presentation/bill_coin/view/bill_page.dart';
import 'package:general/src/features/profile/presentation/exchange_diamond/view/exchange_diamond_page.dart';
import 'package:general/src/features/profile/presentation/exchange_diamond/view/rechange_diamond_page.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/view/page/f_f_f_screen.dart';
import 'package:general/src/features/profile/presentation/levels/view/level_page.dart';
import 'package:general/src/features/profile/presentation/medals/view/medals_page.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/edit_info_screen/edit_profile_screen.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/add_or_delete_block/add_or_delete_block_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';
import 'package:general/src/features/profile/presentation/profile/view/profile_screen.dart';
import 'package:general/src/features/profile/presentation/support_people/support_screen.dart';
import 'package:general/src/features/reels/domain/entities/reel_entity.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/main_reels_screen.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/play_myreels_view.dart';
import 'package:general/src/features/room/presentation/black_list_in_room/view/black_list_room_page.dart';
import 'package:general/src/features/room/presentation/component/room_header/room_activity/room_activity_screen.dart';
import 'package:general/src/features/room/presentation/create_room/view/create_room_page.dart';
import 'package:general/src/features/room/presentation/manager/manager_get_config_key/get_config_keys_bloc.dart';
import 'package:general/src/features/room/presentation/music/view/component/music_list.dart';
import 'package:general/src/features/room/presentation/room_handler/room_handler_screen.dart';
import 'package:general/src/features/room/presentation/super_bomb/view/widgets/super_boom_rules_screen.dart';
import 'package:general/src/features/room/presentation/theme/view/theme_dialog.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/live_ended/live_ended_screen.dart';
import 'package:general/src/features/room_live/compnents/music/view/music_page.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/start_live_main_screen.dart';
import 'package:general/src/features/room_live/view/video_live_home_screens/single_video_home.dart';
import 'package:general/src/features/setting/presentation/about_us/view/about_us_page.dart';
import 'package:general/src/features/setting/presentation/account_setting/bind_number/bind_number_bloc.dart';
import 'package:general/src/features/setting/presentation/account_setting/view/account_setting_page.dart';
import 'package:general/src/features/setting/presentation/account_setting/view/page/bind_number_screen.dart';
import 'package:general/src/features/setting/presentation/bloc_list/bloc/block_list_bloc.dart';
import 'package:general/src/features/setting/presentation/bloc_list/block_list_screen.dart';
import 'package:general/src/features/setting/presentation/delete_account/view/delete_account_page.dart';
import 'package:general/src/features/setting/presentation/invitation/view/invit_screen_dtails.dart';
import 'package:general/src/features/setting/presentation/invitation/view/widgets/parent_users_screen.dart';
import 'package:general/src/features/setting/presentation/settings_screen.dart';
import 'package:general/src/features/setting/setting.dart';
import 'package:general/src/features/vip/presentation/view/vip_screen.dart';

import '../../../reels_viewer/src/share/share_internel_screen.dart';
import '../../features/agency/presentation/charge_agency/view/component/recharg_coins/view/records/records_screen.dart';
import '../../features/agency/presentation/search_agency_screen/view/agency_search.dart';
import '../../features/chats/presentation/chat_request/view/chat_request_page.dart';
import '../../features/chats/presentation/notification/view/notification_screen.dart';
import '../../features/chats/presentation/official_message/view/official_message_screen.dart';
import '../../features/home/presentation/banner/view/banner_screen.dart';
import '../../features/profile/presentation/bill_coin/view/coins_record_page.dart';
import '../../features/profile/presentation/bill_coin/view/diamond_record_page.dart';
import '../../features/profile/presentation/bill_coin/view/recharge_record_page.dart';
import '../../features/profile/presentation/exchange_diamond/view/rechange_coins_page.dart';
import '../../features/reels/presentation/main_reels_page/view/components/add_video_screen/trimmer_package_test/edit_video.dart';

class Routes {
  static const String splash = "/";
  static const String login = "/login_page";
  static const String register = "/register_page";
  static const String addInformation = "/add_info_page";
  static const String otp = "/otp_page";
  static const String recoverPassword = "/recover_password_page";
  static const String createPassword = "/create_password_page";
  static const String layout = "/layout_page";
  static const String chatPage = "/chat_page";
  static const String profile = "/profile";
  static const String notFound = "/not_found";
  static const String searchScreen = "/search_screen";
  static const String reelsScreen = "/reels_screen";
  static const String myReelsView = "/my_reels_view";
  static const String addVideoScreen = "/add_video_screen";
  static const String fileUploaderTest = "/fileUploaderTest";
  static const String onBoardingScreen = "/on_boarding_screen";
  static const String privacyPolicyScreen = "/privacy_policy_screen";
  static const String refreshScreen = "/refresh_screen";
  static const String messages = "/messages_page";
  static const String signUpScreen = "/sign_up_screen";
  static const String editInfo = "/edit_info";
  static const String editProfile = "/edit_profile";
  static const String friendFollowing = "/f_f_f_screen";
  static const String visitor = "/visitor";
  static const String levelScreen = "/level_screen";
  static const String vipPage = "/vip_page";
  static const String bannerScreen = "/banner_screen";
  static const String shareScreenInternal = "/shareScreenInternal";
  static const String endedLiveScreen = "/EndedLiveScreen";

  ///family
  static const String familyScreen = "/family_screen";
  static const String createFamilyScreen = "/create_family_screen";
  static const String familyRankPage = "/family_rank_screen";
  static const String familyRequests = "/family_requests";
  static const String familyMembers = "/family_members";
  static const String deleteScreen = "/deleteScreen";
  static const String createFamilyIntro = "/create_family_intro";

  ///chat
  static const String chatPageBody = "/chat_page_body";
  static const String officialMessageScreen = "/official_message_screen";
  static const String systemMessageScreen = "/system_message_screen";
  static const String groupChatScreen = "/group_chat_screen";
  static const String editVideoScreen = "/edit_video_screen";
  static const String fullScreenImage = "/full_screen_image";
  static const String videoPlayerScreen = "/video_player_screen";
  static const String mallScreen = "/mall_screen";
  static const String mallScreenEntry = "/mall_screen_entry";
  static const String bagScreen = "/bag_screen";
  static const String coinsPage = "/coins_page";
  static const String cpStorePage = "/cpStorePage";

  ///agency
  static const String newAgencyScreen = "/new_agency_screen";
  static const String searchForAgencyScreen = "/search_for_agency_screen";
  static const String agencySearch = "/agency_search";
  static const String identitySetting = "/identity_setting";
  static const String withDrawScreen = "/withdraw_screen";
  static const String successTransferScreen = "/success_transfer_screen";
  static const String createAgencyScreen = "/create_agency_screen";

  static const String infoChargeAgencyScreen = "/info_charge_agency_screen";
  static const String detailsChargeAgency = "/details_charge_agency";
  static const String joinRequestsScreen = "/join_requests_screen";
  static const String shippingAgentRequestsDetails =
      "/shipping_agent_requests_details";
  static const String shippingAgentWithdrawel =
      "/shipping_agent_withdrawel_screen";
  static const String chargeAgencyScreen = "/charge_agency_screen";
  static const String withdrawalRequestScreen = "/withdrawal_request_screen";
  static const String hostWithdrawel = "/host_withdrawel_screen";

  ///profile
  static const String profileScreen = "/profile_screen";
  static const String userProfile = "/user_profile_screen";
  static const String vipScreen = "/vip_screen";
  static const String medalsScreen = "/medals_screen";
  static const String addMultiPicture = "/AddMultiPicture";

  ///settings
  static const String settingsScreen = "/settings_screen";
  static const String languageScreen = "/language_screen";
  static const String privacyScreen = "/privacy_screen";
  static const String privacy = "/privacy_policy_screen";
  static const String accountSettingPage = "/account_setting_screen";
  static const String deleteAccountPage = "/delete_account_screen";
  static const String problemReportsScreen = "/problem_reports_screen";
  static const String aboutUsPage = "/about_us_page";
  static const String roomScreen = "/room_screen";
  static const String roomHandlerScreen = "/room_handler_screen";
  static const String musicList = "/music_list";
  static const String musicSingleLivePage = "/Music_Single_Live_Page";
  static const String billPage = "/bill_page";
  static const String exchangeDiamondPage = "/exchange_diamond_page";
  static const String rechargeDiamondPage = "/recharge_diamond_page";
  static const String rechargeCoindPage = "/recharge_coin_page";
  static const String tabBarViewDiamonds = "/view_diamonds";
  static const String rankScreen = "/rank_screen";
  static const String createNewPassword = "/create_new_password";
  static const String changePhoneScreen = "/change_phone_screen";
  static const String changePhoneNewScreen = "/change_phone_new_screen";
  static const String taskPage = "/task_page";
  static const String bindNumber = "/bind_number";
  static const String createRoomPage = "/create_room_page";
  static const String adminsRoomPage = "/admins_room_page";
  static const String blackListRoomPage = "/blackListRoomPage";
  static const String settingScreenRoom = "/settingScreen";
  static const String themePage = "/theme_page";
  static const String blockList = "/block_list_page";
  static const String supportScreen = "/support_screen";
  static const String intro = "/intro";
  static const String editProfileNameOrBio = "/edit_profile_name_or_bio";
  static const String countriesScreen = "/countries_screen";
  static const String activityMessagePage = "/activity_message_page";

  static const String notificationScreen = "/notification_screen";
  static const String chatRequestPage = "/chatRequestPage";
  static const String webViewEvents = "/web_view_events";
  static const String cpPage = "/cpPage";
  static const String inviteScreen = "/inviteScreen";
  static const String inviteUser = "/inviteUser";
  static const String filterRoomPage = "/filterRoomPage";
  static const String chatsPage = "/chatsPage";
  static const String rechargeRecord = "/recharge_record";
  static const String diamondRecord = "/diamond_record";
  static const String coinsRecord = "/coins_record";
  static const String rechargeCoinsScreen = "/RechargeCoinsScreen";
  static const String recordsScreen = "/recordsScreen";
  static const String cpRank = "/cp_rank";
  static const String gamesPage = "/gamesPage";
  static const String momentContent = "/momentContentPage";
  static const String updateHostAgencyScreen = "/updateHostAgencyScreen";
  static const String agencySettingScreen = "/AgencySettingScreen";
  static const String herosScreen = "/HerosScreen";
  static const String adminsScreen = "/AdminsScreen";
  static const String starsScreen = "/StarsScreen";
  static const String giftRankScreen = "/GiftRankScreen";
  static const String superBoomRulesScreen = "/SuperBoomRulesScreen";
  static const String startLive = "/LiveStreamScreen";
  static const String roomActivityScreen = "/RoomActivityScreen";
  static const String singleVideoHomeScreen = "/singleVideoHomeScreen";
  static const String hostsAgencyDollarsRecordsScreen =
      "/HostsAgencyDollarsRecordsScreen";
  static const String agencyMemberChargesHistoryScreen =
      "/agencyMemberChargesHistoryScreen";
  static const String agencyMembersHistoryScreen =
      "/agencyMembersHistoryScreen";

  static Map<String, Widget Function(BuildContext)> routes = {
    Routes.webViewEvents: (context) {
      final settings = ModalRoute.of(context)?.settings;
      Map<String, dynamic> args = settings?.arguments as Map<String, dynamic>;
      String url = args['url'] as String;
      String type = args['type'] as String;
      return WebViewEvents(url: url, type: type);
    },

    Routes.endedLiveScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      RoomEntity roomEntity = settings?.arguments as RoomEntity;
      return EndedLiveScreen(
        roomEntity: roomEntity,
      );
    },
    Routes.refreshScreen: (context) {
      return const RefreshScreen();
    },

    Routes.singleVideoHomeScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      RoomParameter roomPramiter = settings?.arguments as RoomParameter;
      return SingleVideoHome(
        userImage: MyDataModel.getInstance().profile?.image ?? '',
        name: MyDataModel.getInstance().name ?? '',
        userID: (MyDataModel.getInstance().id ?? 0),
        ownerId: roomPramiter.ownerId,
        isLocked: roomPramiter.isLocked,
        fromDynamicLink: roomPramiter.fromDynamicLink,
        isHost: roomPramiter.ownerId ==
            (MyDataModel.getInstance().id ?? 0).toString(),
      );
    },

    Routes.startLive: (context) {
      final settings = ModalRoute.of(context)?.settings;
      MyRoomsModel roomData = settings?.arguments as MyRoomsModel;
      return LiveStreamScreen(roomData: roomData);
    },

    Routes.filterRoomPage: (context) {
      final settings = ModalRoute.of(context)?.settings;
      FilterRoomsParam param = settings?.arguments as FilterRoomsParam;
      return FilterRoomPage(param: param);
    },
    Routes.groupChatScreen: (context) => GroupChatScreen(),
    Routes.roomActivityScreen: (context) => const RoomActivityScreen(),
    Routes.superBoomRulesScreen: (context) => const SuperBoomRulesScreen(),
    Routes.agencyMemberChargesHistoryScreen: (context) =>
        const AgencyMemberChargesHistoryScreen(),
    Routes.gamesPage: (context) => const GamesPage(),
    Routes.chatsPage: (context) => const ChatsPage(),
    Routes.rechargeRecord: (context) {
      return const RechargeRecord();
    },
    Routes.diamondRecord: (context) {
      return const DiamondRecord();
    },
    Routes.coinsRecord: (context) {
      return const CoinsRecord();
    },
    Routes.recordsScreen: (context) {
      return const RecordsScreen();
    },
    Routes.rechargeCoinsScreen: (context) {
      return const RechargeCoinsScreen();
    },
    Routes.cpPage: (context) => const CpPage(),
    Routes.chatRequestPage: (context) => const ChatRequestPage(),
    Routes.activityMessagePage: (context) => const ActivityMessagePage(),
    Routes.countriesScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      bool pramiter = settings?.arguments as bool;
      return CountriesScreen(isEditProfile: pramiter);
    },

    Routes.updateHostAgencyScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      InformationAgencyEntity parameter =
          settings?.arguments as InformationAgencyEntity;
      return UpdateHostAgencyScreen(data: parameter);
    },

    Routes.musicList: (context) => const MusicListWidget(),
    Routes.musicSingleLivePage: (context) => const MusicSingleLivePage(),

    Routes.editProfile: (context) {
      MyDataModel dataModel =
          ModalRoute.of(context)?.settings.arguments as MyDataModel;

      return EditProfileScreen(data: dataModel);
    },

    Routes.momentContent: (context) {
      final settings = ModalRoute.of(context)?.settings;
      MomentContentParameter momentContentParameter =
          settings?.arguments as MomentContentParameter;
      return MomentContentScreen(
        currentMoment: momentContentParameter.currentMoment,
        type: momentContentParameter.type,
        momentBloc: momentContentParameter.momentBloc,
        currentMomentIndex: momentContentParameter.currentMomentIndex,
        momentId: momentContentParameter.momentId,
      );
    },

    Routes.roomScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      RoomParameter roomPramiter = settings?.arguments as RoomParameter;
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => di<GetConfigKeysBloc>()),
          BlocProvider(create: (context) => di<UpdateRoomBloc>()),
        ],
        child: RoomScreen(
          userModel: roomPramiter.myDataModel,
          isHost: roomPramiter.isHost,
          isLocked: roomPramiter.isLocked,
          roomId: roomPramiter.roomId,
          ownerId: roomPramiter.ownerId,
          isGame: roomPramiter.isGame,
          isExit: roomPramiter.isExit,
          fromDynamicLink: roomPramiter.fromDynamicLink,
          gameDataEntity: roomPramiter.gameDataEntity,
          imageColorEntity: roomPramiter.imageColorEntity,
          specialIdImage: roomPramiter.specialIdImage,
        ),
      );
    },

    Routes.roomHandlerScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      String roomId = settings?.arguments as String;
      return RoomHandlerScreen(
        roomId: roomId,
      );
    },

    Routes.splash: (context) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: di<SplashBloc>()),
          BlocProvider.value(value: di<ConfigAppBloc>()),
          BlocProvider.value(value: di<ColorsBloc>()),
        ],
        child: const SplashPage(),
      );
    },
    Routes.login: (context) {
      return BlocProvider.value(
        value: di<LoginBloc>(),
        child: const LoginPage(),
      );
    },
    Routes.register: (context) {
      final settings = ModalRoute.of(context)?.settings;
      final args = settings?.arguments as Map<String, dynamic>?;

      final String countryName = args?["countryName"] ?? "";
      final String countryCode = args?["countryCode"] ?? "";
      final TextEditingController phoneNumber = args?["poneNumber"] ?? "";

      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => RegisterBloc(di<RegisterUc>())),
          BlocProvider.value(value: di<OtpBloc>()),
          BlocProvider.value(value: di<SendCodeBloc>()),
          BlocProvider.value(value: di<RecoverPasswordBloc>()),
          BlocProvider.value(value: di<LoginBloc>()),
        ],
        child: RegisterPage(
          phoneNumber: phoneNumber,
          countryName: countryName,
          countryCode: countryCode,
        ),
      );
    },
    Routes.otp: (context) {
      final settings = ModalRoute.of(context)?.settings;
      final params = settings?.arguments as SendCodeParameter;

      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: di<SendCodeBloc>()),
          BlocProvider.value(value: di<RecoverPasswordBloc>()),
          BlocProvider.value(value: di<ChangePhoneBloc>()),
          BlocProvider.value(value: di<AccountBloc>()),
          BlocProvider.value(value: di<AddInformationBloc>()),
          BlocProvider.value(value: di<RegisterBloc>()),
        ],
        child: OtpPage(parameter: params),
      );
    },
    Routes.recoverPassword: (context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: di<RecoverPasswordBloc>()),
            BlocProvider.value(value: di<SendCodeBloc>()),
            BlocProvider.value(value: di<OtpBloc>()),
          ],
          child: const RecoverPasswordPage(),
        ),

    Routes.deleteScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      final String familyId = settings?.arguments as String;
      return SafeArea(
          child: DeleteScreen(
        familyId: familyId,
      ));
    },

    Routes.createPassword: (context) {
      final settings = ModalRoute.of(context)?.settings;
      final params = settings?.arguments as Map<String, dynamic>;
      return BlocProvider<RecoverPasswordBloc>.value(
        value: di<RecoverPasswordBloc>(),
        child: NewPasswordPage(
          code: '${params['code']}',
          phone: '${params['phone']}',
        ),
      );
    },
    Routes.createNewPassword: (context) {
      final settings = ModalRoute.of(context)?.settings;
      final params = settings?.arguments as Map<String, String>;
      return BlocProvider<ResetPasswordBloc>.value(
        value: di<ResetPasswordBloc>(),
        child: NewRecoverPasswordPage(
          code: '${params['code']}',
          phone: '${params['phone']}',
        ),
      );
    },
    Routes.addInformation: (context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: di<AddInformationBloc>()),
            BlocProvider.value(value: di<RegisterBloc>()),
          ],
          child: const AddInformationPage(),
        ),
    Routes.layout: (context) => const LayoutPage(),
    Routes.intro: (context) {
      final String? error =
          ModalRoute.of(context)?.settings.arguments as String?;
      return IntroPage(error: error);
    },
    Routes.onBoardingScreen: (context) => const OnBoardingScreen(),
    Routes.systemMessageScreen: (context) => const SystemMessagesScreen(),
    Routes.adminsRoomPage: (context) {
      final String ownerId =
          ModalRoute.of(context)?.settings.arguments as String;
      return AdminsRoomPage(
        ownerId: ownerId,
      );
    },

    Routes.blackListRoomPage: (context) {
      final String roomId =
          ModalRoute.of(context)?.settings.arguments as String;
      return BlockListRoomPage(
        roomId: roomId,
      );
    },

    Routes.settingScreenRoom: (context) {
      final EnterRoomModel roomData =
          ModalRoute.of(context)?.settings.arguments as EnterRoomModel;
      return SettingScreen(
        roomData: roomData,
      );
    },
    Routes.billPage: (context) => const BillPage(),

    Routes.addMultiPicture: (context) {
      final bool? param = ModalRoute.of(context)?.settings.arguments as bool?;
      return AddMultiPicture(
        isInProfile: param,
      );
    },

    Routes.medalsScreen: (context) => const MedalsPage(),
    Routes.vipScreen: (context) {
      final NavigateVipParameter? param =
          ModalRoute.of(context)?.settings.arguments as NavigateVipParameter?;
      return VipScreen(
        parameter: param,
      );
    },

    Routes.themePage: (context) {
      final String? param =
          ModalRoute.of(context)?.settings.arguments as String?;
      return ThemePage(ownerId: param ?? '');
    },
    Routes.exchangeDiamondPage: (context) => const ExchangeDiamondPage(),
    Routes.rechargeDiamondPage: (context) => const RechargeDiamondPage(),

    Routes.rechargeCoindPage: (context) => const RechargeCoinsdPage(),

    // Family Routes
    Routes.familyScreen: (context) {
      final String id = ModalRoute.of(context)?.settings.arguments as String;

      return FamilyScreen(
        familyId: id,
      );
    },
    Routes.createFamilyScreen: (context) {
      final createFamilyScreenParam =
          ModalRoute.of(context)?.settings.arguments != null
              ? ModalRoute.of(context)?.settings.arguments as CreateFamilyParam
              : null;

      return ManagerFamilyPage(
        data: createFamilyScreenParam?.data,
      );
    },
    Routes.createFamilyIntro: (context) => const CreateFamilyIntro(),

    Routes.familyRankPage: (context) => const FamilyRankPage(),
    Routes.createRoomPage: (context) => const CreateRoomPage(),
    Routes.friendFollowing: (context) {
      final int numberPage = ModalRoute.of(context)?.settings.arguments as int;

      return FFFScreen(index: numberPage);
    },

    Routes.familyRequests: (context) {
      final String id = ModalRoute.of(context)?.settings.arguments as String;
      return FamilyRequestsPage(
        id: id,
      );
    },
    Routes.familyMembers: (context) {
      final MemberFamilyParam param =
          ModalRoute.of(context)?.settings.arguments as MemberFamilyParam;

      return FamilyMemberPage(
        param: param,
      );
    },

    Routes.messages: (context) {
      final MessagesParameter parameter =
          ModalRoute.of(context)?.settings.arguments as MessagesParameter;
      return MessagesPage(params: parameter);
    },
    // Profile Routes
    Routes.profileScreen: (context) => const ProfilePage(),
    Routes.mallScreen: (context) {
      final int index =
          (ModalRoute.of(context)?.settings.arguments ?? 0) as int;
      return MallPage(index: index);
    },

    Routes.cpStorePage: (context) => const CpStorePage(),
    Routes.mallScreenEntry: (context) => const MallScreenEntry(),
    Routes.bagScreen: (context) => const BagPage(),
    Routes.levelScreen: (context) => const LevelPage(),
    Routes.bannerScreen: (context) => const BannerScreen(),
    Routes.coinsPage: (context) => const CoinsScreen(),
    Routes.settingsScreen: (context) => const SettingsScreen(),
    Routes.languageScreen: (context) {
      final bool isAfterSplash =
          ModalRoute.of(context)?.settings.arguments as bool;
      return LanguageScreen(
        isAfterSplash: isAfterSplash,
      );
    },
    Routes.privacyScreen: (context) => const PrivacyScreen(),
    Routes.accountSettingPage: (context) => BlocProvider(
          create: (context) => di<SendCodeBloc>(),
          child: AccountSettingPage(),
        ),
    Routes.deleteAccountPage: (context) => const DeleteAccountPage(),
    Routes.problemReportsScreen: (context) => const ProblemReportsScreen(),
    Routes.aboutUsPage: (context) => const AboutUsPage(),
    Routes.privacy: (context) => const PrivacyPolicyPage(),
    // Routes.searchScreen: (context) => const SearchScreen(),
    Routes.searchScreen: (context) => const SearchScreen(),
    Routes.reelsScreen: (context) {
      String? reelId = ModalRoute.of(context)?.settings.arguments != null
          ? ModalRoute.of(context)?.settings.arguments as String
          : null;
      return ReelsScreen(
        reelId: reelId,
      );
    },
    Routes.myReelsView: (context) {
      PlayMyReelParam param =
          ModalRoute.of(context)?.settings.arguments as PlayMyReelParam;

      return PlayMyReelsView(
        param: param,
        getReelsBloc: param.getReelsBloc,
        reelViewerBloc: param.reelViewerBloc,
      );
    },
    Routes.addVideoScreen: (context) {
      final SendVideoParam sendVideoMessageParam =
          ModalRoute.of(context)?.settings.arguments as SendVideoParam;

      return EditVideo(
        sendVideoMessageParam: sendVideoMessageParam,
      );
      //return AddVideoScreen(file: file,);
    },
    Routes.userProfile: (context) {
      final UserProfileParameter? userProfileParameter =
          ModalRoute.of(context)?.settings.arguments as UserProfileParameter?;

      return UserProfileScreen(
        userId: userProfileParameter?.userId,
        data_: userProfileParameter?.userData,
        comesFromRoom: userProfileParameter?.comesFromRoom ?? false,
      );
    },
    Routes.shareScreenInternal: (context) {
      ReelsEntity? reelEntity =
          ModalRoute.of(context)?.settings.arguments as ReelsEntity;
      return ShareReelInternalScreen(
        reelEntity: reelEntity,
      );
    },
    Routes.hostWithdrawel: (context) {
      final CoinsScreenParam param =
          ModalRoute.of(context)?.settings.arguments as CoinsScreenParam;
      return HostWithdrawelScreen(
        param: param,
      );
    },
    Routes.agencySearch: (context) => const AgencySearch(),
    Routes.newAgencyScreen: (context) {
      final String? agencyId =
          ModalRoute.of(context)?.settings.arguments as String?;
      return AgencyManagerScreen(
        agencyId: agencyId,
      );
    },
    Routes.searchForAgencyScreen: (context) => const SearchForAgencyScreen(),
    Routes.createAgencyScreen: (context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: di<AgencyBloc>()),
            BlocProvider.value(value: di<CreateAgencyBloc>()),
          ],
          child: const CreateAgencyScreen(),
        ),
    Routes.identitySetting: (context) {
      return const IdentitySetting();
    },
    Routes.withDrawScreen: (context) {
      final bool isMySalary =
          ModalRoute.of(context)?.settings.arguments as bool;
      return WithdrawScreen(isMySalary: isMySalary);
    },
    Routes.successTransferScreen: (context) {
      final SuccessTransferScreenParam param = ModalRoute.of(context)
          ?.settings
          .arguments as SuccessTransferScreenParam;
      return SuccessTransferScreen(param: param);
    },
    Routes.infoChargeAgencyScreen: (context) => const InfoChargeAgencyScreen(),
    Routes.detailsChargeAgency: (context) => const DetailsChargeAgency(),
    Routes.joinRequestsScreen: (context) => const JoinRequestsScreen(),
    Routes.shippingAgentRequestsDetails: (context) =>
        const ShippingAgentRequestsDetails(),
    Routes.withdrawalRequestScreen: (context) {
      final ShippingAgentsFullDataEntity shippingAgentsFullDataModel =
          ModalRoute.of(context)?.settings.arguments
              as ShippingAgentsFullDataEntity;
      return WithdrawalRequestScreen(
        shippingAgentsFullDataModel: shippingAgentsFullDataModel,
      );
    },

    Routes.shippingAgentWithdrawel: (context) =>
        const ShippingAgentWithdrawalRequestScreen(),
    Routes.chargeAgencyScreen: (context) => const ChargeAgencyScreen(),
    /*  Routes.changePhoneScreen: (context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: di<SendCodeBloc>()),
          ],
          child: const ChangePhoneScreen(),
        ),*/
    Routes.changePhoneNewScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      final params = settings?.arguments as SendCodeParameter;

      return MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (context) => ChangePhoneBloc(
                  changeNumberUseCase: di<ChangeNumberUseCase>())),
          // BlocProvider.value(value: di<ChangePhoneBloc>()),
          BlocProvider.value(value: di<SendCodeBloc>()),
          // BlocProvider.value(value: di<OtpBloc>()),
        ],
        child: ChangeNewPhoneScreen(
          parameter: params,
        ),
      );
    },
    Routes.bindNumber: (context) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: di<AccountBloc>()),
          BlocProvider.value(value: di<OtpBloc>()),
          BlocProvider.value(value: di<SendCodeBloc>()),
        ],
        child: const BindNumberScreen(),
      );
    },

    Routes.blockList: (context) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: di<GetBlockListBloc>()),
          BlocProvider.value(value: di<AddOrRemoveBlock>()),
        ],
        child: const BlockListScreen(),
      );
    },

    Routes.supportScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      SupportScreenParam parameter = settings?.arguments as SupportScreenParam;
      return SupportScreen(param: parameter);
    },

    Routes.editProfileNameOrBio: (context) {
      final settings = ModalRoute.of(context)?.settings;
      EditProfileParameter parameter =
          settings?.arguments as EditProfileParameter;
      return EditInfoScreen(params: parameter);
    },

    Routes.rankScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      int parameter = settings?.arguments as int;
      return RankScreen(
        initialIndex: parameter,
      );
    },
    Routes.cpRank: (context) {
      return const CpRank();
    },

    Routes.officialMessageScreen: (context) {
      return const OfficialMessageScreen();
    },
    Routes.notificationScreen: (context) {
      return const NotificationScreen();
    },
    Routes.inviteScreen: (context) => const InviteScreenDetails(),
    Routes.inviteUser: (context) => const ParentUsersScreen(),
    Routes.agencySettingScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      int? initialIndex = settings?.arguments as int?;
      return AgencySettingScreen(
        initialIndex: initialIndex,
      );
    },
    Routes.herosScreen: (context) => const HerosScreen(),
    Routes.starsScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      String agencyId = settings?.arguments as String? ?? '';
      return StarsScreen(agencyId: agencyId);
    },
    Routes.giftRankScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;

      GiftRankArguments parameter = settings?.arguments as GiftRankArguments;
      return GiftRankScreen(
        args: parameter,
      );
    },
    Routes.adminsScreen: (context) {
      final settings = ModalRoute.of(context)?.settings;
      String agencyId = settings?.arguments as String;
      return AdminsScreen(
        agencyId: agencyId,
      );
    },
    Routes.agencyMembersHistoryScreen: (context) =>
        const AgencyMembersHistoryScreen(),
    Routes.hostsAgencyDollarsRecordsScreen: (context) =>
        const HostsAgencyDollarsRecordsScreen(),
  };
}
