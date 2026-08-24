import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/profile/profile_body.dart';
import 'package:general/src/features/room/room.dart';

class UserRoomProfile extends StatelessWidget {
  final EnterRoomModel roomData;
  final String userId;

  const UserRoomProfile({
    super.key,
    required this.roomData,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final int id = int.tryParse(userId) ?? 0;

    final cachedUser = UsersCache().getUser(id);
    if (cachedUser != null) {
      return ProfileBody(
        roomData: roomData,
        userData: cachedUser,
        userId: userId,
        isMyProfile: MyDataModel.getInstance().id.toString() == userId,
      );
    }

    return FutureBuilder<UserInRoomModel?>(
      future: getUsersByIds([id]).then((map) => map[id]),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? const UserInRoomModel();

        return ProfileBody(
          roomData: roomData,
          userData: userData,
          userId: userId,
          isMyProfile: MyDataModel.getInstance().id.toString() == userId,
        );
      },
    );
  }
}
