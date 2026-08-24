import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/presentation/component/buttons/emojie/emojie_widget.dart';
import '../../../../../../core/index.dart';

class EmoijeButton extends StatelessWidget {
  final String userId;
  final String roomId;
  const EmoijeButton({required this.userId, required this.roomId, super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (HomePage.isConnectToInternet == true) {
          bottomDailog(
            context: context,
            widget: EmojieWidget(
              userId: userId,
              roomId: roomId,
            ),
          );
        } else {
          Methods.showToast(
            context,
            message: StringManager.pleaseCheckInternet.tr(),
            isError: true,
          );
        }
      },
      child: CircleAvatar(
        radius: 19.r,
        backgroundColor: Colors.white.withOpacity(.1),
        child: Icon(
          Icons.emoji_emotions,
          color: Colors.white,
          size: 25.sp,
        ),
      ),
    );
  }
}
