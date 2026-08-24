import 'package:general/src/features/auth/domain/entities/colors_entity.dart';
import 'package:general/src/features/auth/domain/use_cases/fetch_colors_uc.dart';
import '../../../../../../reels_viewer/reels_viewer.dart';

part 'colors_event.dart';
part 'colors_state.dart';

class ColorsBloc extends Bloc<ColorsEvent, ColorsState> {
  final FetchColorsUc _fetchColorsUc;

  ColorsBloc(this._fetchColorsUc) : super(const ColorsState()) {
    on<FetchColorsEvent>(_fetchColorsEvent);
  }

  void _fetchColorsEvent(
    FetchColorsEvent event,
    Emitter<ColorsState> emit,
  ) async {
    emit(state.copyWith(reqState: RequestState.loading));
    final result = await _fetchColorsUc();

    result.fold(
      (left) {
        emit(
          state.copyWith(
            reqState: RequestState.error,
            message: NetworkExceptions.getErrorMessage(left),
          ),
        );
      },
      (right) {
        emit(
          state.copyWith(
            reqState: RequestState.loaded,
            message: right.message,
            colors: right.data,
          ),
        );
        handleColors();
      },
    );
  }

  void handleColors() async {
    if (state.colors == null) {
      return;
    }

    if (state.colors?.bottomNav == null) {
      ConstantsManager.isSvgaNavBar = true;
    } else {
      ConstantsManager.isSvgaNavBar = false;
    }

    await HiveManager().saveData(
      KeysManager.USER_BOX,
      KeysManager.BOTTOM_NAV_ICONS_KEY,
      ConstantsManager.isSvgaNavBar,
    );

    if (ConstantsManager.isColorUpdated) {
      //  await deleteExistingKeys();
      final background = state.colors?.background?.value;
      final backgroundType = state.colors?.background?.type;

      if ((background ?? "").isNotEmpty) {
        await HiveManager().saveData(
          KeysManager.USER_BOX,
          KeysManager.BACKGROUND_KEY,
          background,
        );
        await HiveManager().saveData(
          KeysManager.USER_BOX,
          KeysManager.BACKGROUND_TYPE_KEY,
          backgroundType,
        );
      } else {}
    } else {}

    // Apply all colors

    await Methods.applyColorIfValid(
      colorValue: state.colors?.bottomNav?.bottomColor,
      applyColor: (color) {
        ColorManager.bottomNavColor = color;
      },
      hiveKey: KeysManager.BOTTOM_NAV_COLOR_KEY,
    );
    await Methods.applyColorIfValid(
      colorValue: state.colors?.bottomNav?.activeColor,
      applyColor: (color) {
        ColorManager.bottomNavActiveColor = color;
      },
      hiveKey: KeysManager.ACTIVE_COLOR_KEY,
    );
    await Methods.applyColorIfValid(
      colorValue: state.colors?.bottomNav?.inactiveColor,
      applyColor: (color) {
        ColorManager.bottomNavInactiveColor = color;
      },
      hiveKey: KeysManager.INACTIVE_COLOR_KEY,
    );
    await Methods.applyColorIfValid(
      colorValue: state.colors?.textHeaderColor,
      applyColor: (color) {
        ColorManager.headerColor = color;
      },
      hiveKey: KeysManager.HEADER_COLOR_KEY,
    );
    await Methods.applyColorIfValid(
      colorValue: state.colors?.buttonTextColor,
      applyColor: (color) {
        ColorManager.buttonTextColor = color;
      },
      hiveKey: KeysManager.BUTTON_TEXT_COLOR_KEY,
    );
    await Methods.applyColorIfValid(
      colorValue: state.colors?.primaryColor,
      applyColor: (color) {
        ColorManager.primary = color;
      },
      hiveKey: KeysManager.PRIMARY_COLOR_KEY,
    );

    Methods().saveCurrentUtcTimeToCache(TypesCache.color);

    // applyCachedColors();
  }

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
      final hex =
          HiveManager().getData<String>(KeysManager.USER_BOX, entry.key);
      if (hex != null && hex.isNotEmpty) {
        entry.value(Color(int.parse(hex.replaceAll('#', '0xff'))));
      }
    }
  }
}
