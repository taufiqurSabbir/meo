import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/chats/presentation/chats/bloc/manager_get_users_chat/get_users_chat_bloc.dart';
import 'package:general/src/features/chats/presentation/chats/view/chats_page.dart';

import '../../../../../../core/index.dart';

class ChatButton extends StatelessWidget {
  const ChatButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        bottomDailog(
          context: context,
          widget: SizedBox(
            height: MediaQuery.of(context).size.height * .8,
            child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: 10.radiusCircular,
                  topRight: 10.radiusCircular,
                ),
                child: const ChatsPage()),
          ),
        );
      },
      child: BlocBuilder<FetchUsersChatBloc, GetUsersChatState>(
        bloc: di<FetchUsersChatBloc>(),
        builder: (context, state) {
          return CircleAvatar(
            radius: 19.r,
            backgroundColor: Colors.white.withOpacity(.1),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: 0.h
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CircleAvatar(
                        radius: 19.r,
                        backgroundColor: Colors.white.withOpacity(.1),
                        child: Image.asset(

                          AssetsManager.messageIcon,
                          width: 26.w,
                          height: 26.h,
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.totalChatMessages > 0)
                  Positioned(
                    right: 0.h,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Colors.red),
                      child: Text(
                        state.totalChatMessages.toString(),
                        style: context.bodySmall.size(8).colorExt( ColorManager.whiteColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
              ],
            ),
          );
        },
      ),
    );
  }
}
