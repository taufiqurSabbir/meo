import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/features/agency/presentation/charge_agency/view/component/host_withdrawel_screen/bloc/get_setting_manager/get_setting_bloc.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_state.dart';
import 'package:general/src/features/profile/presentation/profile/view/widgets/f_f_f_body.dart';
import 'package:general/src/features/profile/presentation/profile/view/widgets/third_card_body.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/view/switch_account/switch_account_screen.dart';
import 'package:general/src/core/widgets/level_container.dart';
import 'package:general/src/core/widgets/vip_container.dart';
import 'package:shimmer/shimmer.dart';

part 'components/colum_info_body.dart';

part 'components/fifth_card.dart';

part 'components/icon_and_title_body.dart';

part 'components/list_tile_body.dart';

part 'components/profile_body.dart';

part 'components/profile_card.dart';

part 'widgets/coins_or_agency_widget.dart';

part 'widgets/second_card.dart';

part 'widgets/second_card_body.dart';

part 'widgets/user_info_bar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return BackgroundImgWidget(
      child: Scaffold(
        backgroundColor: ColorManager.transparent,
        body: SafeArea(
          child: BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
            bloc: di<FetchUserDataBloc>(),
            builder: (context, state) {
              return RefreshIndicatorWidget(
                onRefresh: () async {
                  di<FetchUserDataBloc>()
                      .add(const FetchMyDataEvent(isLoading: false));
                  di<GetSettingBloc>().add(const GetSettingsEvent());
                  di<MyStoreBloc>().add(const GetMyStoreEvent());
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: HandlingDataWidget(
                    reqState: state.reqState,
                    title: "",
                    subTitle: "",
                    onTap: () => di<FetchUserDataBloc>()
                        .add(const FetchMyDataEvent(isLoading: false)),
                    child: _ProfileBody(
                      data: state.userEntity ?? const MyDataEntity(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
