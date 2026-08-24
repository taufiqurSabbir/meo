import 'package:general/src/features/setting/presentation/invitation/bloc/invite_bloc.dart';
import 'package:general/src/features/setting/presentation/invitation/view/widgets/user_info_card.dart';

import '../../../../../../core/index.dart';

class ParentUsersScreen extends StatefulWidget {
  const ParentUsersScreen({
    super.key,
  });

  @override
  State<ParentUsersScreen> createState() => _ParentUsersScreenState();
}

class _ParentUsersScreenState extends State<ParentUsersScreen> {
  @override
  void initState() {
    di<SendInviteBloc>()
        .add(GetEarnInviteUserEvent());

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  AppBarWidget(
        title: StringManager.invitation.tr(),
      ),
      body: BlocBuilder<SendInviteBloc, SendInviteState>(
        bloc: di<SendInviteBloc>(),
        builder: (BuildContext context, SendInviteState state) {
          return HandlingDataWidget(reqState: state.getInviteUserRequest,
              title: '',
              subTitle: '',
              child: Expanded(
                child: ListView.builder(
                  itemCount: state.getInviteUserSuccess!.length,
                  itemBuilder: (context, i) {
                    return UserDetailsForParent(

                      data: state.getInviteUserSuccess![i],
                    );
                  },
                ),
              )
          );
        },
      ),
    );
  }
}

// switch (stateRequest) {
//   case RequestState.loaded:
//     return SizedBox(
//       width: ConfigSize.screenWidth,
//       height: ConfigSize.screenHeight,
//       child: ListView.builder(
//         itemCount: data.length,
//         itemBuilder: (context, i) {
//           return UserDetailsForParent(
//             data: data[i],
//           );
//         },
//       ),
//     );
//   case RequestState.loading:
//     return const LoadingWidget();
//   case RequestState.error:
//     log('user${message}');
//     return CustomErrorWidget(
//       message: message,
//     );
// }
