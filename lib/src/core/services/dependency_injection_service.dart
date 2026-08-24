import 'package:general/reels_viewer/bloc/reels_viewer_bloc.dart';
import 'package:general/reels_viewer/src/share/bloc/share_reel_bloc.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/agency/domain/use_case/fetch_form_uc.dart';
import 'package:general/src/features/agency/domain/use_case/fetch_more_info_agency.dart';
import 'package:general/src/features/agency/domain/use_case/get_old_agencies.dart';
import 'package:general/src/features/agency/domain/use_case/hosts_agency_dollars_records_uc.dart';
import 'package:general/src/features/agency/domain/use_case/search_user_agency_uc.dart';
import 'package:general/src/features/agency/domain/use_case/update_host_agency_data_uc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/agency_memeber_charges_history/agency_memeber_charges_history_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/fetch_agency_admins/fetch_agency_admins_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/fetch_agency_heros/fetch_agency_heros_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/fetch_agency_stars/fetch_agency_stars_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/fetch_more_info_agency/fetch_more_info_agency_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/get_old_agencies/get_old_agencies_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/hosts_agency_dollars_records/hosts_agency_dollars_records_bloc.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/update_host_agency_data/update_host_agency_data_bloc.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/domain/use_cases/change_phone_us.dart';
import 'package:general/src/features/auth/domain/use_cases/check_phone.dart';
import 'package:general/src/features/auth/domain/use_cases/config_app_uc.dart';
import 'package:general/src/features/auth/domain/use_cases/forget_password_setting_uc.dart';
import 'package:general/src/features/auth/domain/use_cases/get_agency_badges_uc.dart';
import 'package:general/src/features/auth/domain/use_cases/get_vip_frames_uc.dart';
import 'package:general/src/features/auth/domain/use_cases/get_wabbles_uc.dart';
import 'package:general/src/features/auth/domain/use_cases/replace_cover_image_us.dart';
import 'package:general/src/features/auth/presentation/auth_platform/bloc/auth_platform_bloc.dart';
import 'package:general/src/features/auth/presentation/change_phone/bloc/change_number_bloc.dart';
import 'package:general/src/features/auth/presentation/forget_password_setting/reset_password/reset_password_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/config_app/config_app_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/get_agency_badges_bloc/get_agency_badges_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/get_vip_frames_bloc/get_vip_frames_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/get_wabbles_bloc/get_wabbles_bloc.dart';
import 'package:general/src/features/auth/presentation/terms_and_condition/bloc/privacy_policy_bloc.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/chats/domain/repository/chats_repository.dart';
import 'package:general/src/features/chats/domain/usecases/fetch_chat_request_uc.dart';
import 'package:general/src/features/chats/presentation/chat_request/bloc/get_users_chat_request/chat_request_bloc.dart';
import 'package:general/src/features/chats/presentation/group_chat/bloc/group_toggle_app_bar/group_toggle_app_bar_bloc.dart';
import 'package:general/src/features/cp/cp.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/cp/data/cp_repository_imp/cp_repository_imp.dart';
import 'package:general/src/features/cp/domain/cp_use_case/fetch_ranking_cp_uc.dart';
import 'package:general/src/features/cp/presentation/cp_rank/bloc/cp_bloc.dart';
import 'package:general/src/features/cp/presentation/cp_store/bloc/cp_relations/cp_relations_bloc.dart';
import 'package:general/src/features/cp/presentation/cp_store/bloc/cp_request_bloc/cp_request_bloc.dart';
import 'package:general/src/features/family/family.dart';
import 'package:general/src/features/family/presentation/manger_family/bloc/manager_family_bloc.dart';
import 'package:general/src/features/games/data/repository_imp/repository_imp.dart';
import 'package:general/src/features/games/domain/use_cases/fetch_online_users_uc.dart';
import 'package:general/src/features/games/domain/use_cases/fetch_users_gamers_uc.dart';
import 'package:general/src/features/games/domain/use_cases/stop_gamers_uc.dart';
import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/games/presentation/games/bloc/action/action_bloc.dart';
import 'package:general/src/features/games/presentation/meet/bloc/online_users/online_users_bloc.dart';
import 'package:general/src/features/games/presentation/meet/get_users_profile/get_user_profile_bloc.dart';
import 'package:general/src/features/home/domain/home_use_case/daily_prizes_use_case.dart';
import 'package:general/src/features/home/domain/home_use_case/get_carousel_uc.dart';
import 'package:general/src/features/home/domain/home_use_case/open_daily_prizes_use_case.dart';
import 'package:general/src/features/home/domain/home_use_case/search_use_case.dart';
import 'package:general/src/features/home/domain/use_cases/fetch_live_rooms_uc.dart';
import 'package:general/src/features/home/domain/use_cases/fetch_my_room_data_uc.dart';
import 'package:general/src/features/home/domain/use_cases/fetch_top_user_image_rank_uc.dart';
import 'package:general/src/features/home/home.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_bloc.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_top_ranking_manager/fetch_top_ranking_bloc.dart';
import 'package:general/src/features/home/presentation/home/bloc/get_carousel_manager/get_carousel_bloc.dart';
import 'package:general/src/features/home/presentation/search_screen/bloc/search_manager/search_bloc.dart';
import 'package:general/src/features/mall_bag/mall_bag.dart';
import 'package:general/src/features/messages/domain/usecases/upload_video_message_use_case.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/messages/presentation/messages/blocs/send_message_all/send_message_all_bloc.dart';
import 'package:general/src/features/moment/domain/usecases/fetch_moment_gift_use_case.dart';
import 'package:general/src/features/moment/domain/usecases/report_moment_uc.dart';
import 'package:general/src/features/moment/domain/usecases/send_gift_moment_us.dart';
import 'package:general/src/features/moment/moment.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_gift_bloc/moment_gift_bloc.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_likes_bloc/moment_likes_bloc_bloc.dart';
import 'package:general/src/features/moment/presentation/bloc/send_moment_gift_bloc/send_moment_gift_bloc.dart';
import 'package:general/src/features/payment/data/remotely_data_source/payment_remotely_data_source.dart';
import 'package:general/src/features/payment/data/repository_imp/payment_repository_imp.dart';
import 'package:general/src/features/payment/domain/base_repo/payment_base_repo.dart';
import 'package:general/src/features/payment/domain/use_case/buy_coins_use_case.dart';
import 'package:general/src/features/payment/domain/use_case/get_coins_use_case.dart';
import 'package:general/src/features/payment/domain/use_case/google_pay_use_case.dart';
import 'package:general/src/features/payment/presentation/bloc/buy_coins_bloc/buy_coins_bloc.dart';
import 'package:general/src/features/payment/presentation/bloc/fetch_coins/fetch_coins_bloc.dart';
import 'package:general/src/features/payment/presentation/bloc/goole_pay_bloc/goole_pay_bloc.dart';
import 'package:general/src/features/payment/presentation/view/in_app_purchases.dart';
import 'package:general/src/features/profile/domain/profile_use_case/follow_unfollow_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_badges_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_friends_or_followers_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_gold_coin_prices_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_my_all_badge.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_my_data_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_user_data_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_user_intro_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_user_rooms_uc.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_user_supporter_user_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_vistors_usecase.dart';
import 'package:general/src/features/profile/domain/profile_use_case/my_store_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/pick_my_badges_uc.dart';
import 'package:general/src/features/profile/domain/profile_use_case/user_badges_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/user_levels_uc.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_get_f_f_f/get_follower_or_following_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_bloc.dart';
import 'package:general/src/features/profile/presentation/levels/bloc/levels_bloc/levels_bloc.dart';
import 'package:general/src/features/profile/presentation/medals/bloc/badge_bloc/badges_bloc.dart';
import 'package:general/src/features/profile/presentation/medals/bloc/pick_badge_bloc/pick_my_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/medals/bloc/select_badge_bloc/select_badge_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_badge/user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/add_or_delete_block/add_or_delete_block_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/feed_back/feed_back_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_intro_bloc/get_user_intro_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_rooms/get_user_rooms_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_support/get_user_support_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/gift_history_bloc/gift_history_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/user_report_bloc/user_report_bloc.dart';
import 'package:general/src/features/profile/profile.dart';
import 'package:general/src/features/pusher/data/repository/pusher_repository.dart';
import 'package:general/src/features/pusher/domain/usecases/disconnect_pusher_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/init_pusher_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_banner_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_chats_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_close_zego_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_counter_individual_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_game_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_games_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_group_chat_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_lucky_box_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_lucky_gift_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_messages_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_super_boom_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_yallow_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_banner_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_chats_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_counter_individual_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_game_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_group_chat_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_close_zego_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_games_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_lucky_box_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_lucky_gift_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_super_boom_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_yallow_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_banner_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_chats_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_counter_individual_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_game_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_group_chat_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_messages_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_to_close_zego_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_to_games_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_to_lucky_box_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_to_lucky_gift_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_to_super_boom_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_to_yallow_banners_use_case.dart';
import 'package:general/src/features/reels/data/data_source/reels_data_source.dart';
import 'package:general/src/features/reels/data/repo_imp/reels_repo_imp.dart';
import 'package:general/src/features/reels/domain/base_repo/reels_base_repo.dart';
import 'package:general/src/features/reels/domain/use_case/delete_reel_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/get_comments_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/get_following_reels_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/get_my_reels_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/get_reels_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/make_comments_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/make_like_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/update_reel_description_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/upload_reel_use_case.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_comments/get_comments_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_following_reels/get_following_reels_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_reels/get_reels_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/make_comments/make_comments_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/make_like/make_like_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/upload_reel/upload_reel_bloc.dart';
import 'package:general/src/features/room/data/repository_imp/room_repository_imp.dart';
import 'package:general/src/features/room/domain/use_case/add_room_background_uc.dart';
import 'package:general/src/features/room/domain/use_case/block_comments_uc.dart';
import 'package:general/src/features/room/domain/use_case/create_paid_room_us.dart';
import 'package:general/src/features/room/domain/use_case/delete_song.dart';
import 'package:general/src/features/room/domain/use_case/extra_profile_data_uc.dart';
import 'package:general/src/features/room/domain/use_case/fetch_games_images.dart';
import 'package:general/src/features/room/domain/use_case/fetch_zego_credentials_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_agora_token.dart';
import 'package:general/src/features/room/domain/use_case/get_charisma_extra_data_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_free_games_images_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_music_UC.dart';
import 'package:general/src/features/room/domain/use_case/get_my_background_setting_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_my_music_UC.dart';
import 'package:general/src/features/room/domain/use_case/get_mybackground_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_room_activity_data.dart';
import 'package:general/src/features/room/domain/use_case/get_room_activity_web_view_link_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_room_black_list_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_room_credentials.dart';
import 'package:general/src/features/room/domain/use_case/get_super_boom_rules_uc.dart';
import 'package:general/src/features/room/domain/use_case/get_super_boom_videos_uc.dart';
import 'package:general/src/features/room/domain/use_case/kick_microphone.dart';
import 'package:general/src/features/room/domain/use_case/lock_comments_uc.dart';
import 'package:general/src/features/room/domain/use_case/open_game_uc.dart';
import 'package:general/src/features/room/domain/use_case/remove_user_from_black_uc.dart';
import 'package:general/src/features/room/domain/use_case/reset_charisma_uc.dart';
import 'package:general/src/features/room/domain/use_case/send_yallow_banner_uc.dart';
import 'package:general/src/features/room/domain/use_case/start_charisma_uc.dart';
import 'package:general/src/features/room/domain/use_case/upload_song_use_case.dart';
import 'package:general/src/features/room/presentation/black_list_in_room/bloc/black_list_room_bloc.dart';
import 'package:general/src/features/room/presentation/charisma/bloc/charisma_bloc.dart';
import 'package:general/src/features/room/presentation/component/games/paid_games/games_images_bloc.dart';
import 'package:general/src/features/room/presentation/component/messages/bloc/bubble_padding/get_bubble_padding_bloc.dart';
import 'package:general/src/features/room/presentation/component/messages/bloc/get_free_games_images/get_free_games_images_bloc.dart';
import 'package:general/src/features/room/presentation/component/pk/counter_time_pk_widget.dart';
import 'package:general/src/features/room/presentation/component/profile/bloc/extra_data_profile_bloc.dart';
import 'package:general/src/features/room/presentation/component/room_header/room_activity/bloc/get_room_activity_data_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/fetch_gift_bloc/fetch_gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/gift_bloc/gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/send_gift_bloc/send_gift_bloc.dart';
import 'package:general/src/features/room/presentation/lucky_box/widgets/dialog_lucky_box.dart';
import 'package:general/src/features/room/presentation/manager/alpha_gift_manager/alpha_gift_manager_bloc.dart';
import 'package:general/src/features/room/presentation/manager/clear_mode_manager/clear_mode_bloc.dart';
import 'package:general/src/features/room/presentation/manager/emojie_manager/emojie_bloc.dart';
import 'package:general/src/features/room/presentation/manager/fetch_zego_credentials_bloc/fetch_zego_credentials_bloc.dart';
import 'package:general/src/features/room/presentation/manager/get_agora_token/get_agora_token_bloc.dart';
import 'package:general/src/features/room/presentation/manager/get_room_credentials_bloc/get_room_credentials_bloc.dart';
import 'package:general/src/features/room/presentation/manager/host_timer_manager/host_timer_bloc.dart';
import 'package:general/src/features/room/presentation/manager/kick_microphone_manager/kick_microphone_bloc.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_bloc.dart';
import 'package:general/src/features/room/presentation/manager/manager_get_config_key/get_config_keys_bloc.dart';
import 'package:general/src/features/room/presentation/manager/manager_pk/pk_bloc.dart';
import 'package:general/src/features/room/presentation/manager/open_game_manager/open_game_bloc.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/presentation/room_comments/block_comments_bloc/block_comments_bloc.dart';
import 'package:general/src/features/room/presentation/super_bomb/bloc/get_super_bombs_bloc/get_super_bombs_bloc.dart';
import 'package:general/src/features/room/presentation/theme/bloc/manager_add_room_backGround/add_room_background_bloc.dart';
import 'package:general/src/features/room/presentation/theme/bloc/manger_get_my_background/get_my_background_bloc.dart';
import 'package:general/src/features/room/presentation/theme/bloc/manger_get_my_background_setting/get_my_background_setting_bloc.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/get_youtube_videos/get_youtube_videos_bloc.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/delete_song/delete_song_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/upload_song/upload_song_bloc.dart';
import 'package:general/src/features/setting/data/data_source/remote_data_source.dart';
import 'package:general/src/features/setting/data/repo_imp/settings_repo_imp.dart';
import 'package:general/src/features/setting/domain/base_repo/settings_base_repository.dart';
import 'package:general/src/features/setting/domain/use_case/add_invitation_code.dart';
import 'package:general/src/features/setting/domain/use_case/add_new_account_us.dart';
import 'package:general/src/features/setting/domain/use_case/delete_account_uc.dart';
import 'package:general/src/features/setting/domain/use_case/explain_invitation_us.dart';
import 'package:general/src/features/setting/domain/use_case/get_block_list_usecase.dart';
import 'package:general/src/features/setting/domain/use_case/get_invite_user_us.dart';
import 'package:general/src/features/setting/domain/use_case/get_my_accounts_us.dart';
import 'package:general/src/features/setting/domain/use_case/get_my_earn_invite.dart';
import 'package:general/src/features/setting/domain/use_case/privacy_policy_uc.dart';
import 'package:general/src/features/setting/domain/use_case/send_invitation_code_us.dart';
import 'package:general/src/features/setting/domain/use_case/switch_account_uc.dart';
import 'package:general/src/features/setting/presentation/account_setting/bind_number/bind_number_bloc.dart';
import 'package:general/src/features/setting/presentation/bloc_list/bloc/block_list_bloc.dart';
import 'package:general/src/features/setting/presentation/delete_account/bloc/delete_account_bloc.dart';
import 'package:general/src/features/setting/presentation/invitation/bloc/invite_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_bloc.dart';
import 'package:general/src/features/setting/setting.dart';
import 'package:general/src/features/vip/data/vip_repository_imp/vip_repository_imp.dart';
import 'package:general/src/features/vip/domain/use_case/buy_vip_use_case.dart';
import 'package:general/src/features/vip/domain/use_case/get_vip_center_use_case.dart';
import 'package:general/src/features/vip/domain/use_case/send_vip_uc.dart';
import 'package:general/src/features/vip/domain/use_case/use_vip.dart';
import 'package:general/src/features/vip/vip.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/agency/presentation/host_agency/bloc/search_manager/search_user_agency_bloc.dart';
import '../../features/auth/domain/use_cases/fetch_colors_uc.dart';
import '../../features/auth/domain/use_cases/pusher_credentials_uc.dart';
import '../../features/auth/presentation/splash/colors_bloc/colors_bloc.dart';
import '../../features/auth/presentation/splash/pusher_credentials_bloc/pusher_credentials_bloc.dart';
import '../../features/family/domain/use_case/get_all_family_use_case.dart';
import '../../features/family/presentation/family_rank/bloc/get_all_family/get_all_family_bloc.dart';
import '../../features/home/domain/home_use_case/get_banner_usecase.dart';
import '../../features/home/presentation/banner/banner_bloc/banner_bloc.dart';
import '../../features/mall_bag/domain/mall_bag_use_case/send_from_bag_use_case.dart';
import '../../features/mall_bag/domain/mall_bag_use_case/send_from_mall_use_case.dart';
import '../../features/mall_bag/presentation/bag/bloc/bag_send_bloc/bag_send_bloc.dart';
import '../../features/mall_bag/presentation/mall/bloc/mall_send_bloc/mall_send_bloc.dart';
import '../../features/messages/domain/usecases/send_message_all_uc.dart';
import '../../features/messages/presentation/messages/blocs/text_field_bloc/text_field__bloc.dart';
import '../../features/moment/domain/usecases/get_moment_likes_uc.dart';
import '../../features/payment/domain/use_case/redirect_link_use_case.dart';
import '../../features/profile/domain/profile_use_case/levels_badges_uc.dart';
import '../../features/room/domain/use_case/check_admin_owner_uc.dart';
import '../../features/room/domain/use_case/get_bubble_pading_uc.dart';
import '../../features/room/domain/use_case/get_super_bomb_UC.dart';
import '../../features/room/presentation/manager/check_admin_owner_manager/check_admin_owner_bloc.dart';
import '../../features/vip/domain/use_case/get_vip_user_bag_uc.dart';

final di = GetIt.instance;

class DependencyInjectionService {
  static Future<void> init() async {
    //! Shared
    final PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();
    di.registerLazySingleton<Methods>(() => Methods());
    final preferences = await SharedPreferences.getInstance();
    di.registerLazySingleton(() => preferences);
    di.registerLazySingleton<DioFactory>(() => DioFactory());
    // di.registerSingleton<NavigationService>(NavigationService());

    // remote_data_source
    di.registerLazySingleton<BaseAuthenticationRemoteDataSource>(
      () => AuthenticationRemoteDataSourceImp(
        dio: di<DioFactory>(),
      ),
    );
    di.registerLazySingleton<BasePusherRepository>(
      () => PusherRepositoryImp(
        di<BasePusherRemoteDataSource>(),
      ),
    );
    di.registerLazySingleton<BaseMessagesRepository>(
      () => MessagesRepositoryImp(
        di<BaseMessagesRemoteDataSource>(),
      ),
    );
    di.registerLazySingleton<ChatsRepository>(
      () => ChatsRepositoryImp(di()),
    );
    di.registerLazySingleton<BaseMessagesRemoteDataSource>(
      () => MessagesRemoteDataSourceImp(di()),
    );

    di.registerLazySingleton<BaseMallMyBagRemoteDataSource>(
      () => MallMyBagRemoteDataSourceImp(
        di<DioFactory>(),
      ),
    );
    di.registerLazySingleton<BaseGamesRemoteDataSource>(
      () => GamesRemoteDataSoursImp(
        di<DioFactory>(),
      ),
    );

    di.registerLazySingleton<ChatsRemoteDataSource>(
      () => ChatsRemoteDataSourceImp(
        di<DioFactory>(),
      ),
    );
    // repo
    di.registerLazySingleton<BaseAuthenticationRepository>(
      () => AuthenticationRepositoryImp(
        di<BaseAuthenticationRemoteDataSource>(),
      ),
    );
    di.registerLazySingleton<BaseMallMyBagRepository>(
      () => MallMyBagRepositoryImp(
        di<BaseMallMyBagRemoteDataSource>(),
      ),
    );
    di.registerLazySingleton<BaseGamesRepository>(
      () => GamesRepositoryImp(
        di(),
      ),
    );
    di.registerLazySingleton<CharismaBloc>(() => CharismaBloc(
        startCharismaUC: di(),
        resetCharismaUC: di(),
        getCharismaExtraDataUC: di()));
    di.registerLazySingleton(() => GetRoomCredentialsBloc(di()));
    di.registerLazySingleton(() => GetAgoraTokenBloc(di()));
    di.registerLazySingleton(() => MessagesBloc());
    di.registerLazySingleton(() => TextFieldBloc());
    di.registerLazySingleton(() => PusherCredentialsBloc(di()));
    di.registerLazySingleton(() => FetchExtraDataBloc(di()));
    di.registerLazySingleton(() => CpBloc(di()));
    di.registerLazySingleton(() => FetchChatRequestBloc(di(), di()));
    di.registerLazySingleton(() => DeleteMessageBloc(di()));
    di.registerLazySingleton(() => DeleteChatBloc(deleteChatUseCase: di()));
    di.registerLazySingleton(() => UserOnlineBloc(di()));
    di.registerLazySingleton(() => SearchUserAgencyBloc(di()));
    di.registerLazySingleton(() => CheckAdminOwnerBloc(di()));
    di.registerLazySingleton(() => HostTimerBloc());
    di.registerLazySingleton(() => SearchUserAgencyUc(di()));
    di.registerLazySingleton<BasePusherRemoteDataSource>(
      () => PusherRemoteDataSourceImp(pusher: pusher),
    );
    di.registerLazySingleton(() => StartCharismaUC(di()));
    di.registerLazySingleton(() => PusherCredentialsUc(di()));
    di.registerLazySingleton(() => ExtraProfileDataUc(di()));
    di.registerLazySingleton(() => ResetCharismaUC(di()));
    di.registerLazySingleton(() => CheckAdminOwnerUc(di()));
    di.registerLazySingleton(() => GetCharismaExtraDataUC(di()));
    di.registerLazySingleton<InitPusherUseCase>(() => InitPusherUseCase(di()));

    di.registerLazySingleton<SubscribeChatsUseCase>(
        () => SubscribeChatsUseCase(di()));
    di.registerLazySingleton<UnSubscribeChatsUseCase>(
        () => UnSubscribeChatsUseCase(di()));
    di.registerLazySingleton<ListenToChatsUseCase>(
        () => ListenToChatsUseCase(di()));

    di.registerLazySingleton<SubscribeGameUseCase>(
        () => SubscribeGameUseCase(di()));
    di.registerLazySingleton<UnSubscribeGameUseCase>(
        () => UnSubscribeGameUseCase(di()));
    di.registerLazySingleton<ListenToGameUseCase>(
        () => ListenToGameUseCase(di()));

    di.registerLazySingleton<SubscribeGroupChatUseCase>(
        () => SubscribeGroupChatUseCase(di()));
    di.registerLazySingleton<UnSubscribeGroupChatUseCase>(
        () => UnSubscribeGroupChatUseCase(di()));

    di.registerLazySingleton<ListenToGroupChatUseCase>(
        () => ListenToGroupChatUseCase(di()));

    di.registerLazySingleton<DisconnectPusherUseCase>(
        () => DisconnectPusherUseCase(di()));
    di.registerLazySingleton<SubscribeMessagesUseCase>(
        () => SubscribeMessagesUseCase(di()));
    di.registerLazySingleton<UnSubscribeMessagesUseCase>(
        () => UnSubscribeMessagesUseCase(di()));
    di.registerLazySingleton<ListenToMessagesUseCase>(
        () => ListenToMessagesUseCase(di()));
    di.registerLazySingleton<SubscribeCounterIndividualUseCase>(
        () => SubscribeCounterIndividualUseCase(di()));
    di.registerLazySingleton<UnSubscribeCounterIndividualUseCase>(
        () => UnSubscribeCounterIndividualUseCase(di()));
    di.registerLazySingleton<ListenToCounterIndividualUseCase>(
        () => ListenToCounterIndividualUseCase(di()));
    () => ListenToCounterIndividualUseCase(di());
    di.registerLazySingleton<SubscribeBannersUseCase>(
        () => SubscribeBannersUseCase(di()));
    di.registerLazySingleton<UnSubscribeBannersUseCase>(
        () => UnSubscribeBannersUseCase(di()));
    di.registerLazySingleton<ListenToBannersUseCase>(
        () => ListenToBannersUseCase(di()));
    di.registerLazySingleton<SubscribeLuckyBoxBannersUseCase>(
        () => SubscribeLuckyBoxBannersUseCase(di()));
    di.registerLazySingleton<UnSubscribeLuckyBoxBannersUseCase>(
        () => UnSubscribeLuckyBoxBannersUseCase(di()));
    di.registerLazySingleton<ListenToLuckyBoxBannersUseCase>(
        () => ListenToLuckyBoxBannersUseCase(di()));

    di.registerLazySingleton<SubscribeGamesBannersUseCase>(
        () => SubscribeGamesBannersUseCase(di()));
    di.registerLazySingleton<UnSubscribeGamesBannersUseCase>(
        () => UnSubscribeGamesBannersUseCase(di()));
    di.registerLazySingleton<ListenToGamesBannersUseCase>(
        () => ListenToGamesBannersUseCase(di()));

    di.registerLazySingleton<SubscribeLuckyGiftBannersUseCase>(
        () => SubscribeLuckyGiftBannersUseCase(di()));
    di.registerLazySingleton<UnSubscribeLuckyGiftBannersUseCase>(
        () => UnSubscribeLuckyGiftBannersUseCase(di()));
    di.registerLazySingleton<ListenToLuckyGiftBannersUseCase>(
        () => ListenToLuckyGiftBannersUseCase(di()));

    di.registerLazySingleton<SubscribeYallowBannersUseCase>(
        () => SubscribeYallowBannersUseCase(di()));
    di.registerLazySingleton<UnSubscribeYallowBannersUseCase>(
        () => UnSubscribeYallowBannersUseCase(di()));
    di.registerLazySingleton<ListenToYallowBannersUseCase>(
        () => ListenToYallowBannersUseCase(di()));

    di.registerLazySingleton<SubscribeSuperBoomBannersUseCase>(
        () => SubscribeSuperBoomBannersUseCase(di()));
    di.registerLazySingleton<UnSubscribeSuperBoomBannersUseCase>(
        () => UnSubscribeSuperBoomBannersUseCase(di()));
    di.registerLazySingleton<ListenToSuperBoomBannersUseCase>(
        () => ListenToSuperBoomBannersUseCase(di()));

    di.registerLazySingleton<SubscribeCloseZegoUseCase>(
        () => SubscribeCloseZegoUseCase(di()));
    di.registerLazySingleton<UnSubscribeCloseZegoUseCase>(
        () => UnSubscribeCloseZegoUseCase(di()));
    di.registerLazySingleton<ListenToCloseZegoUseCase>(
        () => ListenToCloseZegoUseCase(di()));

    di.registerLazySingleton<GetSuperBombsBloc>(
        () => GetSuperBombsBloc(di(), di(), di()));
    di.registerLazySingleton<GetSuperBombUC>(() => GetSuperBombUC(di()));
    di.registerLazySingleton<GetSuperBoomVideosUC>(
        () => GetSuperBoomVideosUC(di()));
    di.registerLazySingleton<GetSuperBoomRulesUC>(
        () => GetSuperBoomRulesUC(di()));
    di.registerLazySingleton<FetchMyRoomDataUc>(() => FetchMyRoomDataUc(di()));
    di.registerLazySingleton<GetAgoraTokenUC>(() => GetAgoraTokenUC(di()));
    di.registerLazySingleton<GetRoomCredentialsUC>(
        () => GetRoomCredentialsUC(di()));
    di.registerLazySingleton<FetchCountriesUc>(() => FetchCountriesUc(di()));
    di.registerLazySingleton<SendCodeUc>(() => SendCodeUc(di()));
    di.registerLazySingleton(() => LoginUC(di()));
    di.registerLazySingleton(() => CheckPhoneUC(di()));
    di.registerLazySingleton(() => FetchColorsUc(di()));
    di.registerLazySingleton(() => FetchChatRequestUC(di()));
    di.registerLazySingleton(() => DeleteAccountUc(di()));
    di.registerLazySingleton(() => PrivacyPolicyUseCase(di()));
    di.registerLazySingleton(() => CreateRoomUC(di()));
    di.registerLazySingleton(() => GetAllRoomTypesUC(di()));
    di.registerLazySingleton(() => CpRequestUseCase(di()));
    di.registerLazySingleton(() => GetCpRelationsUseCase(di()));
    di.registerLazySingleton(() => GetBannerUseCase(di()));
    di.registerLazySingleton(() => SignInWithGoogleUC(di()));
    di.registerLazySingleton(() => SignInWithAppleUC(di()));
    di.registerLazySingleton(() => SignInWithHuaweiUC(di()));
    di.registerLazySingleton(() => RegisterUc(di()));
    di.registerLazySingleton(() => BannerBloc(
          getBannerUseCase: di(),
        ));
    di.registerLazySingleton(() => GetFreeGamesImagesBloc(
          di(),
        ));
    di.registerLazySingleton(() => AddInfoUc(di()));
    di.registerLazySingleton(() => GetFreeGamesImagesUC(di()));
    di.registerLazySingleton(() => ReplaceCoverImageUseCase(repo: di()));
    di.registerLazySingleton(() => ForgetPasswordUC(di()));
    di.registerLazySingleton<FetchRoomsUC>(() => FetchRoomsUC(di()));
    di.registerLazySingleton<FetchLiveRoomsUC>(() => FetchLiveRoomsUC(di()));
    di.registerLazySingleton<LevelsBadgesUc>(
        () => LevelsBadgesUc(baseRepositoryProfile: di()));
    di.registerLazySingleton<UserLevelsUc>(
        () => UserLevelsUc(baseRepositoryProfile: di()));

    //explore
    di.registerLazySingleton<FetchGamesUC>(() => FetchGamesUC(di()));
    di.registerLazySingleton<FetchRankingUC>(() => FetchRankingUC(di()));
    di.registerLazySingleton<FetchRankingCpUC>(() => FetchRankingCpUC(di()));
    di.registerLazySingleton<FetchGamesRoomUC>(() => FetchGamesRoomUC(di()));
    di.registerLazySingleton<FetchUsersUC>(() => FetchUsersUC(di()));
    di.registerLazySingleton<IgnoreUserUC>(() => IgnoreUserUC(di()));
    di.registerLazySingleton<LikeUserUC>(() => LikeUserUC(di()));

    //chat
    di.registerLazySingleton(() => OnlineUserUC(di()));
    di.registerLazySingleton(() => CloseChatUC(di()));
    di.registerLazySingleton(() => DeleteChatUC(di()));
    di.registerLazySingleton(() => DeleteMessageUC(di()));
    // di.registerLazySingleton(() => EditMessageUC(di()));
    // di.registerLazySingleton(() => FetchChatUC(di()));
    // di.registerLazySingleton(() => FetchGroupMessageUC(di()));
    // di.registerLazySingleton(() => FetchAppMessageUC(di()));
    di.registerLazySingleton(() => FetchMessagesUC(di()));
    di.registerLazySingleton(() => MakeReactUC(di()));
    // di.registerLazySingleton(() => PinChatToTopUC(di()));
    // di.registerLazySingleton(() => SendGroupMassageUC(di()));
    // di.registerLazySingleton(() => RemovePinChatToTopUC(di()));
    di.registerLazySingleton(() => SendMessageUC(di()));
    di.registerLazySingleton(
        () => SendMessageAllUseCase(baseRepositoryChat: di()));
    di.registerLazySingleton(() => GetBillHistoryUC(di()));
    di.registerLazySingleton(() => OpenDailyPrizeUC(di()));
    di.registerLazySingleton(() => DailyPrizesUseCase(di()));
    di.registerLazySingleton(() => GetSystemChatUC(di()));
    di.registerLazySingleton(() => FetchUsersGamersUC(di()));
    di.registerLazySingleton(() => StopGamersUc(di()));
    di.registerLazySingleton(() => GetLuckyBoxUC(di()));
    di.registerLazySingleton(() => PickUpLuckyBoxUc(di()));
    di.registerLazySingleton(() => SendLuckyBoxUc(di()));

    // bloc
    di.registerLazySingleton(() => FetchAgencyAdminsBloc(
          di(),
        ));
    di.registerLazySingleton(() => FetchAgencyAdminsUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => FetchAgencyHerosBloc(
          di(),
        ));
    di.registerLazySingleton(() => FetchAgencyHerosUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => FetchAgencyStarsBloc(
          di(),
        ));
    di.registerLazySingleton(() => FetchAgencyStarsUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => FetchMoreInfoAgencyBloc(di(), di()));
    di.registerLazySingleton(() => FetchMoreInfoAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => HostSAgencyDataUC(
          repository: di(),
        ));
    di.registerLazySingleton<DeleteAccountBloc>(
        () => DeleteAccountBloc(deleteAccountUc: di()));
    di.registerLazySingleton<GetUserProfilesBloc>(
        () => GetUserProfilesBloc(getAllProfileUsersUseCase: di()));
    di.registerLazySingleton<PrivacyPolicyBloc>(
        () => PrivacyPolicyBloc(privacyPolicyUseCase: di()));
    di.registerFactory<SplashBloc>(() => SplashBloc());

    di.registerLazySingleton<BillBloc>(() => BillBloc(getBillHistoryUC: di()));
    di.registerLazySingleton<ReelViewerBloc>(() => ReelViewerBloc());
    di.registerLazySingleton<ShareReelBloc>(() => ShareReelBloc());
    di.registerLazySingleton<AuthPlatformBloc>(
      () => AuthPlatformBloc(
        signInWithGoogleUC: di(),
        signInWithAppleUC: di(),
        signInWithHuaweiUC: di(),
      ),
    );
    di.registerLazySingleton(
      () => FetchUserDataBloc(
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
      ),
    );

    di.registerFactory(
      () => FetchUserDataBloc(
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
        di(),
      ),
      instanceName: 'registerFactory',
    );

    di.registerLazySingleton(() => GiftHistoryBloc(giftHistoryUseCase: di()));
    di.registerFactory(
        () => GiftHistoryBloc(
              giftHistoryUseCase: di(),
            ),
        instanceName: 'registerFactory');
    di.registerLazySingleton(() => ColorsBloc(di()));
    di.registerLazySingleton(() => GetUserIntroBloc(getUserIntroUseCase: di()));
    di.registerFactory(() => GetUserIntroBloc(getUserIntroUseCase: di()),
        instanceName: 'registerFactory');
    di.registerLazySingleton(() => FeedbackBloc());
    di.registerLazySingleton(() => LuckyBoxBloc(di(), di(), di()));
    di.registerLazySingleton<ExploreBloc>(
        () => ExploreBloc(di(), di(), di(), di(), di()));
    di.registerFactory<LoginBloc>(
        () => LoginBloc(loginUC: di(), checkPhoneUC: di()));
    di.registerLazySingleton<CreateRoomBloc>(
        () => CreateRoomBloc(di(), di(), di()));
    di.registerFactory<RegisterBloc>(() => RegisterBloc(di()));
    di.registerLazySingleton<AddInformationBloc>(
      () => AddInformationBloc(addInfoUc: di()),
    );
    di.registerLazySingleton<ActionBloc>(() => ActionBloc(di(), di()));

    di.registerLazySingleton<OtpBloc>(() => OtpBloc(di()));
    di.registerLazySingleton<FetchCountryLinkUc>(
        () => FetchCountryLinkUc(di()));
    di.registerLazySingleton<CountriesBloc>(() => CountriesBloc(di(), di()));
    di.registerFactory<SendCodeBloc>(() => SendCodeBloc(di()));
    di.registerFactory<GetRoomActivityDataBloc>(
        () => GetRoomActivityDataBloc(di(), di()));
    di.registerLazySingleton<GetSystemChatBloc>(
        () => GetSystemChatBloc(getSystemChatUC: di()));
    di.registerLazySingleton<DailyPrizesBloc>(() =>
        DailyPrizesBloc(dailyPrizesUseCase: di(), openDailyPrizeUC: di()));
    di.registerFactory<RecoverPasswordBloc>(
        () => RecoverPasswordBloc(di<ForgetPasswordUC>()));
    di.registerLazySingleton<LayoutBloc>(() => LayoutBloc());
    di.registerLazySingleton<ManagerFamilyBloc>(
        () => ManagerFamilyBloc(createFamilyUseCase: di(), editFamilyUC: di()));

    ///bloc
    di.registerLazySingleton(
      () => ShowAgencyBloc(showAgencymUsecase: di()),
    );

    di.registerLazySingleton(
      () => GetVipFramesBloc(di()),
    );
    di.registerLazySingleton(
      () => GetAgencyBadgesBloc(di()),
    );
    di.registerLazySingleton(
      () => GetWabblesBloc(di()),
    );

    di.registerLazySingleton(
      () => DiamondBloc(
          getReplaceWithGoldUseCase: di(), exchangeDiamondsUseCase: di()),
    );
    di.registerLazySingleton(
      () => JoinToAgenciesBloc(joinToAgencyUC: di()),
    );
    di.registerLazySingleton(
      () => MakeUserAdminBloc(makeUserAdminUseCase: di()),
    );
    di.registerLazySingleton(
      () => LeaveAgencyBloc(leaveAgencyUC: di()),
    );
    di.registerLazySingleton(
      () => KickOutAgencyBloc(kickOutAgencyUC: di()),
    );
    di.registerLazySingleton(
      () => InformationAgencyBloc(informationAgencyUC: di()),
    );
    di.registerLazySingleton(
      () => AgencyRequestsActionBloc(agencyRequestsActionUC: di()),
    );
    di.registerLazySingleton(
      () => AgencyRequestsBloc(agencyRequestsUC: di()),
    );
    di.registerLazySingleton(
      () => AgencyMemberBloc(agencyMemberUC: di()),
    );
    di.registerLazySingleton(
      () => AgencyTimeBloc(agencyHistoryUC: di()),
    );
    di.registerLazySingleton(
      () => AgencySearchBloc(agencySearchUC: di() , fetchFormUc: di()),
    );
    di.registerLazySingleton(
      () => AgencyHostReportBloc(useCase: di()),
    );
    di.registerLazySingleton(
      () => ChargeToBloc(chargeToUseCases: di()),
    );
    di.registerLazySingleton(
      () => ChargeDollarsForUserBloc(chargeDollarsForUserUC: di()),
    );
    di.registerFactory(
      () => CreateAgencyBloc(createAgencyUseCase: di()),
    );
    di.registerLazySingleton(
      () =>
          AgencyBloc(agencyRequestInfoUseCase: di(), cancelAgencyUseCase: di()),
    );
    di.registerLazySingleton(
      () => UseUnUseBloc(
          unUseBagItemUseCase: di(),
          useBagItemUseCase: di(),
          unUseBagItemSpecialIdUC: di()),
    );
    di.registerLazySingleton(
      () => GetPaymentsGetwaysDataBloc(
        getPaymentGetwaysUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetShippingAgentsRequestsBloc(
        getShippingAgentRequestsUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => SendWithdrawalRequestBloc(
        sendWithdrawalRequestUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetShippingCountriesBloc(
        getShippingMoneyCountriesUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => MakeShippingAgentRequestActionBloc(
        shippingAgentRequestActionUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => ChargeCoinForUserBloc(
        chargeCoinForUserUC: di(),
      ),
    );
    di.registerLazySingleton(
      () => MakeShippingAgentToAdminWithdrawalRequestBloc(
        useCase: di(),
      ),
    );
    di.registerLazySingleton(() => GetChargeAgencyDetailsBloc(
          getAgencyDetailsInfoUseCase: di(),
        ));

    di.registerLazySingleton(
      () => GetChargeAgencyBloc(
        getAgencyInfoUC: di(),
      ),
    );
    di.registerLazySingleton(
      () => MallBuyBloc(buyUseCase: di(), buyMallSpecialIdUC: di()),
    );
    di.registerLazySingleton(
      () => MallSendBloc(sendUseCase: di()),
    );
    di.registerLazySingleton(
      () => SendConfirmationRequestBloc(
        useCase: di(),
      ),
    );
    di.registerLazySingleton(() => FetchUsersChatBloc(di(), di()));
    di.registerLazySingleton(() => SendMessagesBloc(di(), di(), di()));
    di.registerLazySingleton(() => SendMessageAllBloc(di()));
    di.registerLazySingleton(() => MakeReactBloc(di()));
    di.registerLazySingleton(
      () => UpdateChargeAgencyBloc(
        updateChargeAgencyUC: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetShippingAgentsFullDataModelBloc(
        getShippingAgentsFullDataModel: di(),
      ),
    );
    di.registerLazySingleton(
      () => DeleteFamilyBloc(deleteFamilyUseCse: di()),
    );
    di.registerLazySingleton(
      () => GetAllFamilyBloc(getAllFamilyUseCase: di()),
    );
    di.registerLazySingleton(
      () => ChangeUserTypeBloc(changeFamilyUserTypeUC: di()),
    );
    di.registerLazySingleton(
      () => FamilyMemberBloc(getFamilyMember: di()),
    );
    di.registerLazySingleton(
      () => FamilyRemoveUserBloc(removeFamilyUserUC: di()),
    );
    di.registerLazySingleton(
      () => GetFamilyRankingBloc(getFamilyRankingUseCase: di()),
    );
    // di.registerLazySingleton(() => TimerBloc());
    di.registerLazySingleton(
      () => JoinFamilyBloc(joinFamilyUseCase: di()),
    );
    di.registerLazySingleton(
      () => TakeActionBloc(familyTakeActionUC: di()),
    );
    di.registerLazySingleton(
      () => FamilyRequestBloc(getFamilyRequestsRoomsUC: di()),
    );

    di.registerLazySingleton(
      () => ExitFamilyBloc(exitFamilyUseCase: di()),
    );
    di.registerLazySingleton(
      () => FamilyRoomBloc(getFamilyRoomsUseCase: di()),
    );
    di.registerLazySingleton(
      () => ShowFamilyBloc(showFamilyUseCase: di()),
    );
    di.registerLazySingleton(
      () => MyBagBloc(getBackPackUseCase: di()),
    );
    di.registerLazySingleton(
      () => MallBloc(getMallDataUseCase: di()),
    );
    di.registerLazySingleton(
      () => BagSendBloc(sendUseCase: di()),
    );

    di.registerLazySingleton(
      () => SearchBloc(searchUseCase: di()),
    );

    di.registerLazySingleton(
      () => GetFollowerOrFollowingBloc(
        getFriendsOrFollowersUseCase: di(),
        getVisitorsUc: di(),
      ),
    );
    di.registerLazySingleton(
      () => FollowBloc(makeFollowUseCase: di(), makeUnFollowUseCase: di()),
    );
    di.registerLazySingleton(
      () => LevelBloc(
        /* allLevelsUsecase: di(), */
        levelsBadgesUc: di(),
        userLevelUc: di(),
      ),
    );
    di.registerLazySingleton(
      () => GoldCoinBloc(
        getGoldCoinPricesUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => MyStoreBloc(
        getMyStoreUseCase: di(),
      ),
    );

    di.registerLazySingleton(
      () => MangerGetVipPrevBloc(
        getVipPrevUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => PrivacyBloc(
          activePrivacyUseCase: di(), disActivePrivacyUseCase: di()),
    );
    di.registerLazySingleton(
      () => MakeProblemReportBloc(
        makeProblemReportUseCase: di(),
      ),
    );
    // di.registerLazySingleton(
    //       () => GetQuestionsBloc(
    //      supportQuestionsUs:  di(),
    //   ),
    // );

    di.registerLazySingleton(
      () => SwitchAccountBloc(
        getMyAccountsUseCase: di(),
        addNewAccountUseCase: di(),
        switchAccountUseCase: di(),
      ),
    );
    // di.registerLazySingleton(
    //   () => UserLocalSearchBloc([]),
    // );

    di.registerLazySingleton(
      () => AccountBloc(
        bindGoogleUseCase: di(),
        bindNumberUseCase: di(),
        changePassUseCase: di(),
      ),
    );

    di.registerLazySingleton(
      () => RoomHandlerBloc(enterRoomUC: di()),
    );
    di.registerLazySingleton(() => SendGiftBloc(di()));
    di.registerLazySingleton(() => FetchGiftBloc(di()));
    di.registerFactory(
      () => GetConfigKeysBloc(getConfigKeyUc: di()),
    );
    di.registerLazySingleton(
      () => EmojieBloc(emojieUseCase: di()),
    );
    di.registerLazySingleton(() => RankingRoomBloc(di()));
    di.registerLazySingleton(
      () => ThemeBloc(di()),
    );
    di.registerLazySingleton(
      () => OnRoomBloc(
        exitRoomUC: di(),
        backGroundUseCase: di(),
        changeRoomModeUC: di(),
        upMicUseCase: di(),
        leaveMicUC: di(),
        muteMicUC: di(),
        unMuteMicUC: di(),
        lockMicUC: di(),
        unLockMicUC: di(),
        removePassRoomUC: di(),
        sendYallowBannerUC: di(),
        lockCommentsUC: di(),
        unLockCommentsUC: di(),
      ),
    );
    di.registerLazySingleton(
      () => PKBloc(
        showPKUC: di(),
        startPKUC: di(),
        closePKUC: di(),
        hidePKUC: di(),
      ),
    );
    di.registerLazySingleton(() => KickoutBloc(kickoutUC: di()));
    di.registerLazySingleton(() => BlockCommentsBloc(di()));
    di.registerLazySingleton(
      () => LuckyGiftBannerBloc(
        sendLuckyGiftUc: di(),
      ),
    );
    di.registerLazySingleton(
      () => LuckyGiftBannerForReciverBloc(),
    );
    di.registerLazySingleton(
      () => LuckyGiftWinBloc(),
    );
    di.registerLazySingleton(
      () => LuckyGiftAnaimationManagerBloc(),
    );
    di.registerLazySingleton(
      () => AlphaGiftManagerBloc(),
    );
    di.registerLazySingleton(
      () => ClearModeBloc(clearModeUC: di()),
    );

    di.registerLazySingleton(
      () => UpdateRoomBloc(di()),
    );

    di.registerLazySingleton(
      () => AdminRoomBloc(
        di(),
        di(),
        di(),
      ),
    );
    di.registerLazySingleton(
      () => MusicAudioBloc(),
    );
    di.registerLazySingleton(
      () => MusicSingleLiveBloc(),
    );

    di.registerLazySingleton(
      () => UploadSongBloc(
        di(),
        di(),
        di(),
        di(),
        di(),
      ),
    );
    di.registerLazySingleton(
      () => DeleteSongBloc(
        di(),
      ),
    );

    di.registerLazySingleton(
      () => GetBadgesBloc(getBadgesUseCase: di(), getMyAllBadgeUC: di()),
    );
    di.registerFactory(
        () => GetBadgesBloc(getBadgesUseCase: di(), getMyAllBadgeUC: di()),
        instanceName: 'registerFactory');
    di.registerLazySingleton(
      () => PickMyBadgesBloc(pickMyBadgesUC: di()),
    );
    di.registerLazySingleton(
      () => SelectionBloc(),
    );

    di.registerLazySingleton(
      () => UserReportBloc(userReportUseCase: di()),
    );

    di.registerLazySingleton(
      () => GetSupporterBloc(getSupporterDataUseCase: di()),
    );
    di.registerFactory(() => GetSupporterBloc(getSupporterDataUseCase: di()),
        instanceName: 'registerFactory');
    di.registerLazySingleton(
      () => GetCarouselBloc(getCarouselUc: di()),
    );
    di.registerLazySingleton(() => FetchTopUserImageBloc(di()));
    di.registerLazySingleton(
      () => FetchMyRoomDataBloc(fetchMyRoomDataUc: di()),
    );
    di.registerFactory(
      () => ResetPasswordBloc(changePasswordUc: di()),
    );
    di.registerFactory(
      () => ChangePhoneBloc(
        changeNumberUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => HostRequestsBloc(
        getHostRequestsUseCase: di(),
        hostRequestActionUseCase: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetSettingBloc(
        getSettingUC: di(),
      ),
    );
    di.registerLazySingleton(() => GiftBloc());
    di.registerLazySingleton(() => OnlineUsersBloc(di()));
    di.registerLazySingleton(
      () => FetchZegoCredentialsBloc(fetchZegoCredentialsUc: di()),
    );
    di.registerLazySingleton(
      () => OpenGameBloc(openGameUseCase: di()),
    );
    di.registerLazySingleton(
      () => AddRoomBackgroundBloc(addRoomBackgroundUseCase: di()),
    );
    di.registerLazySingleton(() => GetMyBackgroundBloc(di()));
    di.registerLazySingleton(() => GetMyBackgroundSettingBloc(di()));

    di.registerLazySingleton(() =>
        AddOrRemoveBlock(removeBlockUseCase: di(), addBlockUseCase: di()));
    di.registerLazySingleton(() => GetBlockListBloc(getBlockListUseCase: di()));

    di.registerLazySingleton(() => ConfigAppBloc(configAppUseCase: di()));
    di.registerLazySingleton(() => YoutubeBloc());
    di.registerLazySingleton(() => KickMicrophoneBloc(di()));
    di.registerLazySingleton(() => GetYoutubeVideosBloc());
    di.registerLazySingleton(() => MomentBloc(
          fetchMomentUseCase: di(),
          addMomentUseCase: di(),
          deleteMomentUseCase: di(),
          likeMomentUseCase: di(),
          reportMomentUC: di(),
        ));
    di.registerFactory(
        () => MomentBloc(
              fetchMomentUseCase: di(),
              addMomentUseCase: di(),
              deleteMomentUseCase: di(),
              likeMomentUseCase: di(),
              reportMomentUC: di(),
            ),
        instanceName: 'registerFactory');
    di.registerLazySingleton(() => MomentCommentBloc(
        addMomentCommentUseCase: di(),
        deleteMomentCommentUseCase: di(),
        fetchMomentCommentUseCase: di()));
    di.registerLazySingleton(
        () => GetMomentLikesBloc(getMomentLikeUseCase: di()));

    di.registerLazySingleton(() => FetchCoinsBloc(getCoinsUseCase: di()));
    di.registerLazySingleton(() => GooglePayBloc(googlePayUseCase: di()));
    di.registerLazySingleton(
        () => BuyCoinsBloc(buyCoinsUseCase: di(), redirectLinkUseCase: di()));

    di.registerLazySingleton(() => SendInviteBloc(
          sendInvitationCodeUseCase: di(),
          getMyEarnInviteUseCase: di(),
          getEarnInviteUserUseCase: di(),
          explainInviteUseCase: di(),
          addInviteCodeUseCase: di(),
        ));
    di.registerLazySingleton(() => MomentGiftBloc(fetchMomentUseCase: di()));

    di.registerLazySingleton(() => SendMomentGiftBloc(sendMomentGiftUC: di()));
    SetTimerLuckyBox setTimerLuckyBox = SetTimerLuckyBox();
    di.registerLazySingleton(() => setTimerLuckyBox);

    ///use case

    //agency use case
    di.registerLazySingleton(() => AddInviteCodeUseCase(baseRepository: di()));
    di.registerLazySingleton(() => SendYallowBannerUC(di()));
    di.registerLazySingleton(
        () => RedirectLinkUseCase(paymentBaseRepository: di()));
    di.registerLazySingleton(
        () => BuyCoinsUseCase(paymentBaseRepository: di()));
    di.registerLazySingleton(
        () => GooglePayUseCase(paymentBaseRepository: di()));
    di.registerLazySingleton(() => ReportMomentUC(baseRepositoryMoment: di()));
    di.registerLazySingleton(
        () => GetUserRoomsUseCase(baseRepositoryProfile: di()));
    di.registerLazySingleton(() => GetMyBackgroundUseCase(di()));
    di.registerLazySingleton(() => GetMyBackgroundSettingUc(di()));
    di.registerLazySingleton(() => AddRoomBackGroundUseCase(di()));
    di.registerLazySingleton(() => FetchZegoCredentialsUc(di()));
    di.registerLazySingleton(() => OpenGameUseCase(di()));
    di.registerLazySingleton(() => GetPaymentGetwaysUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => SendWithdrawalRequestUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetShippingAgentRequestsUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetShippingMoneyCountriesUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => MakeShippingAgentRequestActionUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => ChargeCoinForUserUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => KickMicroPhoneUC(
          di(),
        ));
    di.registerLazySingleton(() => MakeShippingAgentToAdminWithdrawalRequestUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetChargeAgencyDetailsUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetAgencyInfoUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => SendTransferConfirmationRequestUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => UpdateAgencyInfoUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => GetPreSignedUrlSongUseCase(
          roomBaseRepo: di(),
        ));
    di.registerLazySingleton(() => UploadFileSongToStorageUseCase(
          roomBaseRepo: di(),
        ));
    di.registerLazySingleton(() => NotifyBackendSongUseCase(
          roomBaseRepo: di(),
        ));
    di.registerLazySingleton(() => GetMusicUc(
          di(),
        ));
    di.registerLazySingleton(() => GetMyMusicUc(
          di(),
        ));

    di.registerLazySingleton(() => DeleteSongUC(
          di(),
        ));

    di.registerLazySingleton(() => AgencyRequestInfoUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => CancelAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetShippingAgentsFullDataUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => CreateAgencyUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => ShowAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => ChargeDollarsForUserUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => ChargeToUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => JoinToAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => MakeUserAdminUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetRoomActivityDataUC(
          di(),
        ));
    di.registerLazySingleton(() => GetRoomActivityWebViewLinkUC(
          di(),
        ));
    di.registerLazySingleton(() => LeaveAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => KickOutAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => InformationAgencyUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => AgencyRequestsActionUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => AgencyRequestsUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => AgencyMemberUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => AgencyHistoryUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => AgencySearchUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => AgencyHostReportUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => FetchOnlineUsersUc(
          di(),
        ));
    di.registerLazySingleton(() => GetHostRequestsUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => HostRequestActionUC(
          repository: di(),
        ));
    di.registerLazySingleton(() => GetSettingUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => FetchTopUserImageRankUc(
          di(),
        ));
    di.registerLazySingleton(() => ExchangeDiamondsUC(
          di(),
        ));

    di.registerLazySingleton(() => GetReplaceWithGoldUC(
          di(),
        ));

    di.registerLazySingleton(() => UseUnUseBagItemSpecialIdUC(
          mallBagBaseRepository: di(),
        ));
    di.registerLazySingleton(() => PickMyBadgesUC(di()));
    di.registerLazySingleton(() => GetMyAllBadgeUC(di()));
    di.registerLazySingleton(() => GetBadgesUC(di()));
    di.registerLazySingleton(() => AddAdminUC(
          di(),
        ));
    di.registerLazySingleton(() => RemoveAdminUC(
          di(),
        ));
    di.registerLazySingleton(() => RoomAdminsUC(
          di(),
        ));
    di.registerLazySingleton(() => RemovePassRoomUC(
          di(),
        ));
    di.registerLazySingleton(() => ClearModeUC(
          di(),
        ));
    di.registerLazySingleton(() => EnterRoomUC(
          di(),
        ));

    di.registerLazySingleton(() => UpMicUC(
          di(),
        ));
    di.registerLazySingleton(() => LeaveMicUC(
          di(),
        ));
    di.registerLazySingleton(() => MuteMicUC(
          di(),
        ));

    di.registerLazySingleton(() => UnMuteMicUC(
          di(),
        ));
    di.registerLazySingleton(() => UnLockMicUC(
          di(),
        ));
    di.registerLazySingleton(() => LockMicUC(
          di(),
        ));
    di.registerLazySingleton(() => LockCommentsUC(
          di(),
        ));
    di.registerLazySingleton(() => UnLockCommentsUC(
          di(),
        ));

    di.registerLazySingleton(() => GetCarouselUc(
          di(),
        ));
    di.registerLazySingleton(() => VerifyCodeUC(
          di(),
        ));
    di.registerLazySingleton(() => GetPreSignedUrlmessageVideoUseCase(
          baseMessagesRepository: di(),
        ));
    di.registerLazySingleton(() => UploadFileToStorageMessageVideoUseCase(
          baseMessagesRepository: di(),
        ));
    di.registerLazySingleton(() => SendLuckyGiftUC(
          di(),
        ));
    di.registerLazySingleton(() => GetTopRoomUC(
          di(),
        ));
    di.registerLazySingleton(() => UpdateRoomUC(
          di(),
        ));
    di.registerLazySingleton(() => ExitRoomUC(
          di(),
        ));
    di.registerLazySingleton(() => BackGroundUC(
          di(),
        ));
    di.registerLazySingleton(() => ChangeRoomModeUC(
          di(),
        ));
    di.registerLazySingleton(() => EmojiUC(
          di(),
        ));
    di.registerLazySingleton(() => KickOutUC(di()));
    di.registerLazySingleton(() => ShowPKUC(di()));
    di.registerLazySingleton(() => StartPKUC(di()));
    di.registerLazySingleton(() => BlockCommentsUC(di()));
    di.registerLazySingleton(() => ClosePKUC(
          di(),
        ));
    di.registerLazySingleton(() => HidePKUC(
          di(),
        ));
    di.registerLazySingleton(() => GetConfigKeyUC(
          di(),
        ));
    di.registerLazySingleton(() => SendGiftUC(
          di(),
        ));
    di.registerLazySingleton(() => FetchGiftsUC(
          di(),
        ));
    di.registerLazySingleton(
      () => GetVisitorsUc(baseRepositoryProfile: di()),
    );
    di.registerLazySingleton(
      () => ChangePassUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => ChangeForgetPassUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => AgencyMemeberChargesHistoryBloc(di()),
    );
    di.registerLazySingleton(
      () => AgencyMemberChargesHistoryUC(repository: di()),
    );
    di.registerLazySingleton(
      () => BindNumberUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => BindGoogleUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => MakeProblemReportUseCase(baseRepository: di()),
    );

    di.registerLazySingleton(
      () => GetVipFramesUc(di()),
    );
    di.registerLazySingleton(
      () => GetAgencyBadgesUc(di()),
    );
    di.registerLazySingleton(
      () => GamesImagesBloc(di()),
    );
    di.registerLazySingleton(
      () => FetchGamesImagesUc(di()),
    );
    di.registerLazySingleton(
      () => HostsAgencyDollarsRecordsBloc(di()),
    );
    di.registerLazySingleton(
      () => HostsAgencyDollarsRecordsUC(repository: di()),
    );
    di.registerLazySingleton(
      () => GetWabblesUc(di()),
    );
    // di.registerLazySingleton(
    //       () => SupportQuestionsUs(baseRepository: di()),
    // );
    di.registerLazySingleton(
      () => ActivePrivacyUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => GetBubblePaddingBloc(di()),
    );
    di.registerLazySingleton(
      () => GetBubblePaddingUc(di()),
    );
    di.registerLazySingleton(
      () => DisActivePrivacyUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => GetVipPrivacyUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => GetChargeCoinsHistoryUC(repository: di()),
    );
    di.registerLazySingleton(
      () => GetGoogleCoinsHistoryUC(repository: di()),
    );
    di.registerLazySingleton(
      () => MyStoreUseCase(baseRepositoryProfile: di()),
    );
    di.registerLazySingleton(
      () => GetGoldCoinPricesUseCase(baseRepositoryProfile: di()),
    );
    di.registerLazySingleton(
      () => AllLevelsUseCase(baseRepositoryProfile: di()),
    );
    di.registerLazySingleton(
      () => MakeFollowUseCase(profileBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => MakeUnFollowUseCase(profileBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => GetFriendsOrFollowersUseCase(profileBaseRepository: di()),
    );

    di.registerLazySingleton(
      () => SearchUseCase(di()),
    );

    di.registerLazySingleton(
      () => FetchMyDataUseCase(baseRepositoryProfile: di()),
    );

    di.registerLazySingleton(
      () => CreateFamilyUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => DeleteFamilyUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => GetAllFamilyUseCase(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => ChangeFamilyUserTypeUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => GetFamilyMemberUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => RemoveFamilyUserUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => GetFamilyRankingUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => JoinFamilyUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => FamilyTakeActionUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => GetFamilyRequestsRoomsUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => EditFamilyUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => ExitFamilyUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => GetFamilyRoomsUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => ShowFamilyUC(baseFamilyRepository: di()),
    );
    di.registerLazySingleton(
      () => GetBackBagUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => UnUseBagItemUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => UseBagItemUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => GetMallDataUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => BuyFromMallUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => SendFromMallUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => SendFromBagUseCase(mallBagBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => AddBlockUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => RemoveBlockUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => UserReportUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetUserBadgeUc(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => UserBadgeUc(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => CpBuySeatsUseCase(
        di(),
      ),
    );
    di.registerLazySingleton(
      () => CpProfileUseCase(
        di(),
      ),
    );
    di.registerLazySingleton(
      () => FetchUserDataUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => GiftHistoryUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetUserIntroUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => BuyMallSpecialIdUC(
        mallBagBaseRepository: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetUserSupporterUserCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => ChangeNumberUseCase(
        repo: di(),
      ),
    );
    di.registerLazySingleton(
      () => UseVipUseCase(
        vipBaseRepository: di(),
      ),
    );
    di.registerLazySingleton(
      () => SendVipUc(
        vipBaseRepository: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetVipUserBagUc(
        vipBaseRepository: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetBlockListUseCase(
        baseRepositoryProfile: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetConfigAppUseCase(
        repo: di(),
      ),
    );

    di.registerLazySingleton(
      () => AddMomentCommentUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => AddMomentUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => DeleteMomentCommentUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => FetchMomentCommentUseCase(
        baseMomentRepository: di(),
      ),
    );
    di.registerLazySingleton(
      () => GetMomentLikeUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => DeleteMomentUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => FetchMomentUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => LikeMomentUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => GetRoomBlockListUC(
        di(),
      ),
    );

    di.registerLazySingleton(
      () => GetMyAccountsUseCase(
        repository: di(),
      ),
    );
    di.registerLazySingleton(
      () => SwitchAccountUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => AddNewAccountUseCase(baseRepository: di()),
    );
    di.registerLazySingleton(
      () => RemoveUserFromBlackUc(
        di(),
      ),
    );

    di.registerLazySingleton(
      () => GetCoinsUseCase(
        paymentBaseRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => SendInvitationCodeUseCase(
        baseRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => GetMyEarnInviteUseCase(
        baseRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => GetInviteUserUseCase(
        baseRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => ExplainInviteUseCase(
        baseRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => FetchMomentGiftUseCase(
        baseMomentRepository: di(),
      ),
    );

    di.registerLazySingleton(
      () => SendGiftMomentUsGiftUC(
        baseMomentRepository: di(),
      ),
    );
    di.registerLazySingleton(
      () => CreatePaidRoomUs(
        di(),
      ),
    );

    ///repository
    di.registerLazySingleton<CpBaseRepository>(
      () => CpRepositoryImp(baseCpRemotelyDataSource: di()),
    );

    di.registerLazySingleton<SettingsBaseRepository>(
      () => SettingsRepositoryImp(baseRemoteDataSource: di()),
    );

    di.registerLazySingleton<BaseFamilyRepository>(
      () => FamilyRepositoryImp(baseFamilyRemoteDataSource: di()),
    );
    di.registerLazySingleton<AgencyBaseRepository>(
      () => AgencyRepositoryImp(baseAgencyRemotelyDataSource: di()),
    );
    di.registerLazySingleton<ProfileBaseRepository>(
      () => ProfileRepositoryImp(baseProfileRemotelyDataSource: di()),
    );
    di.registerLazySingleton<VipBaseRepository>(
      () => VipRepositoryImp(baseVipRemotelyDataSource: di()),
    );
    di.registerLazySingleton<BaseHomeRepository>(
      () => HomeRepositoryImp(di()),
    );
    di.registerLazySingleton<RoomBaseRepository>(() => RoomRepositoryImp(di()));

    di.registerLazySingleton<BaseMomentRepository>(
      () => MomentRepositoryImp(di()),
    );

    di.registerLazySingleton<PaymentBaseRepository>(
      () => PaymentRepositoryImp(basePaymentRemotelyDataSource: di()),
    );

    ///data source
    di.registerLazySingleton<BaseCpRemotelyDataSource>(
      () => CpRemotelyDataSource(dioFactory: di()),
    );

    di.registerLazySingleton<BaseRemoteDataSource>(
      () => RemoteDataSource(dioFactory: di()),
    );
    di.registerLazySingleton<BaseHomeRemoteDataSource>(
      () => HomeRemoteDataSourceImp(di()),
    );
    di.registerLazySingleton<BaseAgencyRemoteDataSource>(
      () => AgencyRemotelyDataSource(di()),
    );
    di.registerLazySingleton<BaseFamilyRemoteDataSource>(
      () => FamilyDataSource(dioFactory: di()),
    );
    di.registerLazySingleton<BaseProfileRemotelyDataSource>(
      () => ProfileRemotelyDataSource(dioFactory: di()),
    );

    di.registerLazySingleton<BaseVipRemotelyDataSource>(
      () => VipRemotelyDataSource(dioFactory: di()),
    );

    di.registerLazySingleton<BaseRoomRemoteDataSource>(
      () => RoomRemoteDataSourceImp(di()),
    );
    di.registerLazySingleton<BaseMomentRemoteDataSource>(
      () => MomentRemoteDataSourceImp(di()),
    );

    di.registerLazySingleton<BasePaymentRemotelyDataSource>(
      () => PaymentRemotelyDataSource(dioFactory: di()),
    );
    di.registerLazySingleton<ReelsBaseRepo>(
      () => ReelsRepoImp(di()),
    );
    di.registerLazySingleton<ReelsBaseDataSource>(
      () => ReelsDataSourceImp(di()),
    );

    ///common
    di.registerLazySingleton<LanguageBloc>(() => LanguageBloc(HiveManager()));
    di.registerLazySingleton(
      () => LogOutBloc(logOutUseCase: di()),
    );
    di.registerLazySingleton(
      () => BuyVipBloc(buyVipUseCase: di()),
    );
    di.registerLazySingleton(
      () => VipCenterBloc(
        useVipUseCase: di(),
        fetchVipCenterUseCase: di(),
        sendVips: di(),
        getVipMyBag: di(),
      ),
    );

    di.registerLazySingleton(
      () => GroupMassageBloc(
        getGroupMassageUseCase: di(),
        postGroupMassageUseCase: di(),
        listenToGroupChatUseCase: di(),
        unSubscribeGroupChatUseCase: di(),
        subscribeGroupChatUseCase: di(),
      ),
    );
    TimeData timeData = TimeData();
    di.registerLazySingleton(() => timeData);

    // for google and apple pay
    di.registerLazySingleton(() => PurchaseService());

    ///use case
    di.registerLazySingleton(() => FetchChatUC(di()));

    di.registerLazySingleton(
      () => GetVipCenterUseCase(vipBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => CpRequestRespondUseCase(di()),
    );

    di.registerLazySingleton(
      () => BuyVipUseCase(vipBaseRepository: di()),
    );
    di.registerLazySingleton(
      () => FetchGroupMessageUC(di()),
    );

    di.registerLazySingleton(
      () => SendGroupMassageUC(di()),
    );
    di.registerLazySingleton(
      () => UpdateHostAgencyDataUc(di()),
    );
    di.registerLazySingleton(
      () => FetchAgencyRankingUC(di()),
    );

    di.registerLazySingleton<GetPreSignedUrlUseCase>(
        () => GetPreSignedUrlUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<UploadFileToStorageUseCase>(
        () => UploadFileToStorageUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<NotifyBackendUseCase>(
        () => NotifyBackendUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<MakeLikeUseCase>(
        () => MakeLikeUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<MakeCommentsUseCase>(
        () => MakeCommentsUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<GetFollowingReelsUseCase>(
        () => GetFollowingReelsUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<GetCommentsUseCase>(
        () => GetCommentsUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<GetReelsUseCase>(
        () => GetReelsUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<GetOneReelsUseCase>(
        () => GetOneReelsUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<GetMyReelsUseCase>(
        () => GetMyReelsUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<UpdateReelDescriptionUseCase>(
        () => UpdateReelDescriptionUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton<DeleteReelUseCase>(
        () => DeleteReelUseCase(baseRepositoryReels: di()));
    di.registerLazySingleton(() => LogOutUseCase(baseRepository: di()));
    di.registerLazySingleton(() => RankingBloc(
          di(),
          di(),
        ));
    di.registerLazySingleton(() => BlockListRoomBloc(di(), di()));
    di.registerLazySingleton(() => CpRequestBloc(cpRequestUseCase: di()));
    di.registerLazySingleton(() => CpRelationsLevelsBloc(di(), di()));
    di.registerLazySingleton(() => GetCpRelationsBloc(di(), di()));
    di.registerLazySingleton(() => GetOldAgenciesBloc(
          di(),
        ));
    di.registerLazySingleton(() => GetOldAgenciesUC(
          repository: di(),
        ));

    di.registerLazySingleton(() => UserBadgesBloc(getUserBadgeUc: di()));
    di.registerFactory(() => UserBadgesBloc(getUserBadgeUc: di()),
        instanceName: 'registerFactory');

    di.registerLazySingleton(() => GetUserBadgesBloc(userBadgeUc: di()));
    di.registerFactory(() => GetUserBadgesBloc(userBadgeUc: di()),
        instanceName: 'registerFactory');
    di.registerLazySingleton(
        () => CpProfileBloc(cpProfileUseCase: di(), cpBuySeatsUseCase: di()));
    di.registerFactory(
        () => CpProfileBloc(cpProfileUseCase: di(), cpBuySeatsUseCase: di()),
        instanceName: 'registerFactory');

    di.registerLazySingleton(() => GetUserRoomsBloc(getUserRoomsUseCase: di()));
    di.registerFactory(() => GetUserRoomsBloc(getUserRoomsUseCase: di()),
        instanceName: 'registerFactory');
    di.registerLazySingleton<SetTimerPK>(() => SetTimerPK());
    di.registerLazySingleton(() => GroupChatBloc());
    di.registerLazySingleton(() => ToggleAppBarBloc());
    di.registerLazySingleton(() => ToggleGroupAppBarBloc());
    di.registerLazySingleton(
        () => FetchMessagesBloc(di(), di(), di(), di(), di()));
    di.registerLazySingleton<HomeBloc>(() => HomeBloc(di(), di()));
    di.registerLazySingleton<EditInformationBloc>(() =>
        EditInformationBloc(addInfoUc: di(), replaceCoverImageUseCase: di()));
    di.registerLazySingleton<UpdateHostAgencyDataBloc>(
        () => UpdateHostAgencyDataBloc(di()));
    di.registerLazySingleton<GetReelsBloc>(() => GetReelsBloc(
          di(),
          di(),
          di(),
          di(),
          di(),
        ));
    di.registerFactory(
        () => GetReelsBloc(
              di(),
              di(),
              di(),
              di(),
              di(),
            ),
        instanceName: 'registerFactory');

    di.registerFactory(() => ReelViewerBloc(), instanceName: 'registerFactory');

    di.registerLazySingleton<GetCommentsBloc>(() => GetCommentsBloc(di()));
    di.registerLazySingleton<GetFollowingReelsBloc>(
        () => GetFollowingReelsBloc(di()));
    di.registerLazySingleton<MakeCommentsBloc>(() => MakeCommentsBloc(di()));
    di.registerLazySingleton<MakeLikeBloc>(() => MakeLikeBloc(di()));
    di.registerLazySingleton<UploadReelBloc>(
        () => UploadReelBloc(di(), di(), di()));
        di.registerLazySingleton(
      () => FetchFormUc(repository: di()),
    );
    // di.registerLazySingleton<VideoPlayerController>(() {
    //   final controller = VideoPlayerController.networkUrl(
    //     Uri.parse(''),
    //   );
    //   controller.initialize().then((_) {
    //     controller.setLooping(true);
    //     controller.play();
    //   });
    //   return controller;
    // }, dispose: (controller) {
    //   controller.dispose(); 
    // });
  }
}
