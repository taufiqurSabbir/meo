import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/data/model/config_model.dart';
import 'package:general/src/features/auth/domain/use_cases/config_app_uc.dart';
import 'package:general/src/features/auth/presentation/splash/colors_bloc/colors_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/get_vip_frames_bloc/get_vip_frames_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/get_wabbles_bloc/get_wabbles_bloc.dart';
import 'package:general/src/features/room/presentation/component/games/paid_games/games_images_bloc.dart';
import 'package:general/src/features/room/presentation/component/messages/bloc/bubble_padding/get_bubble_padding_bloc.dart';
import 'package:general/src/features/room/presentation/super_bomb/bloc/get_super_bombs_bloc/get_super_bombs_bloc.dart';

part 'config_app_event.dart';
part 'config_app_state.dart';

class ConfigAppBloc extends Bloc<BaseConfigAppEvent, ConfigAppState> {
  final GetConfigAppUseCase configAppUseCase;

  ConfigAppBloc({required this.configAppUseCase})
      : super(const ConfigAppState()) {
    on<ConfigAppEvent>(_configApp);
  }

  Future<void> _configApp(
    ConfigAppEvent event,
    Emitter<ConfigAppState> emit,
  ) async {
    emit(state.copyWith(requestState: RequestState.loading));

    final result = await configAppUseCase(
      ConfigModelBody(
        appVersion: event.versionApp,
        devicePlatform: event.devicePLATFORM,
      ),
    );

    result.fold(
      (failure) {
        emit(state.copyWith(requestState: RequestState.error));
       
      },
      (config) async {
        ConstantsManager.isReelsVisible = config.isShowReels ?? false;
        ConstantsManager.isShowCinemaMode = config.isShowCinemaMode ?? false;
        ConstantsManager.isShowLive = config.isShowLive ?? false;
        ConstantsManager.isShowRoomActivity = config.isShowRoomActivity ?? false;
        ConstantsManager.appURL = config.appURL ?? "";

        final hasToken = Methods.getUserToken().isNotEmpty;

        if (hasToken) {
          emit(
            state.copyWith(
              requestState: RequestState.loaded,
              config: config,
            ),
          );

          final isUpdated = (config.isColorUpdated ?? false);

          ConstantsManager.isColorUpdated = isUpdated;
          if (isUpdated) {
            Methods.printLog(
              "Background updated, fetching colors ${config.isColorUpdated}",
            );
            if (config.isColorUpdated == true) {
              di<ColorsBloc>().add(const FetchColorsEvent());
            }
          } else {
            applyCachedColors();
          }

          if (config.isUpdateBubbles == true) {
            di<GetBubblePaddingBloc>().add(const GetBubblePaddingEvent());
          }

          if (config.isUpdateWabbles == true) {
            di<GetWabblesBloc>().add(GetWabblesEvent());
          }
          if (config.isProfileFrameUpdated == true) {
            di<GetVipFramesBloc>().add(GetVipFramesEvent());
          }
          // if (config.isUpdateAgencyBadges == true) {
          //   di<GetAgencyBadgesBloc>().add(GetAgencyBadgesEvent());
          // }

          if (config.isUpdateSuperBoomVideos == true) {
            di<GetSuperBombsBloc>().add(GetSuperBoomVideosEvent());
          }

          // if (config.isUpdateGamesImage == true) {
          di<GamesImagesBloc>().add(const FetchGamesImagesEvent());
          // }
        } else {
          di<ColorsBloc>().add(const FetchColorsEvent());
          emit(
            state.copyWith(
              requestState: RequestState.empty,
              config: config,
            ),
          );
        }
      },
    );
  }
}

// Apply cached colors
void applyCachedColors() {
  final colorKeys = {
    KeysManager.PRIMARY_COLOR_KEY: (Color c) => ColorManager.primary = c,
    KeysManager.BOTTOM_NAV_COLOR_KEY: (Color c) =>
        ColorManager.bottomNavColor = c,
    KeysManager.ACTIVE_COLOR_KEY: (Color c) =>
        ColorManager.bottomNavActiveColor = c,
    KeysManager.INACTIVE_COLOR_KEY: (Color c) =>
        ColorManager.bottomNavInactiveColor = c,
    KeysManager.HEADER_COLOR_KEY: (Color c) => ColorManager.headerColor = c,
    KeysManager.BUTTON_TEXT_COLOR_KEY: (Color c) =>
        ColorManager.buttonTextColor = c,
  };

  ConstantsManager.isSvgaNavBar = HiveManager().getData<bool>(
          KeysManager.USER_BOX, KeysManager.BOTTOM_NAV_ICONS_KEY) ??
      true;

  for (final entry in colorKeys.entries) {
    final hex = HiveManager().getData<String>(KeysManager.USER_BOX, entry.key);
    if (hex != null && hex.isNotEmpty) {
      entry.value(Color(int.parse(hex.replaceAll('#', '0xff'))));
    }
  }
}
