import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/core/widgets/level_container.dart';
import 'package:general/src/core/widgets/vip_container.dart';
import 'package:general/src/features/room/presentation/component/widgets/pip_widget.dart';
import 'package:general/src/features/setting/domain/entities/get_my_account_entity.dart';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_event.dart';
import 'switch_account_view/bloc/log_out_bloc/log_out_bloc.dart';

part 'switch_account_view/view/widgets/main_card.dart';
part 'switch_account_view/view/widgets/setting_single_item.dart';
part 'switch_account_view/view/widgets/switch_user_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<String> settingsTitles = [
      StringManager.accountSettings.tr(),
      StringManager.language.tr(),
      StringManager.deleteAccount.tr(),
    ];

    List<String> settingsTitles2 = [
      StringManager.aboutUs.tr(),
      StringManager.blockList.tr(),
      StringManager.privacyPolicy.tr(),
      StringManager.vipPrivilege.tr(),
      StringManager.logOut.tr(),
    ];
    final normalPage = BlocListener<LogOutBloc, BaseLogOutState>(
      bloc: di<LogOutBloc>(),
      listener: (context, state) {
        if (state is LogOutSuccess) {
          Methods.disconnectPusher();
          Methods.showToast(context, message: state.message);
          HiveManager.instance.deleteData(
            KeysManager.USER_BOX,
            KeysManager.TOKEN_KEY,
          );
          navKey.currentContext?.pushNamedAndRemoveUntil(Routes.intro);
        } else if (state is LogOutError) {
          Methods.showToast(context, message: state.message);
        }
      },
      child: Scaffold(
        appBar: AppBarWidget(
          backgroundColor: ColorManager.offWhite,
          title: StringManager.settings.tr(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...List.generate(
              settingsTitles.length,
              (index) {
                return Container(
                  width: ScreenUtil().screenWidth,
                  color: ColorManager.white,
                  child: SettingSingleItem(
                    margin: 18.h,
                    title: settingsTitles[index],
                    onTap: ConstantsManager.settingsOnTaps[index],
                  ),
                );
              },
            ),
            3.hBox,
            ...List.generate(
              settingsTitles2.length,
              (index) {
                return SettingSingleItem(
                  margin: 1.5,
                  isPaddingContainer: true,
                  isLogOut: index == 4,
                  title: settingsTitles2[index],
                  onTap:
                      ConstantsManager.settingsOnTaps2(context: context)[index],
                );
              },
            ),
          ],
        ),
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
}
