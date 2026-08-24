import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room/presentation/super_bomb/bloc/get_super_bombs_bloc/get_super_bombs_bloc.dart';
import 'package:general/src/features/room/presentation/super_bomb/view/super_bomb_dialog.dart';
import 'package:general/src/features/room/room.dart';

class SuperBombWidget extends StatelessWidget {
  const SuperBombWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        di<GetSuperBombsBloc>()
            .add(SelectSuperBomb(SuperBoomController.roomBoomLevel.value - 1));
        bottomDailog(
          context: context,
          widget: const SuperBombDialog(),
        );
      },
      child: Stack(
        children: [
          ShowSVGA(
            svgaAssetPath: getImage(SuperBoomController.roomBoomLevel.value),
            height: 80.h,
            width: 80.w,
          ),
          ShowSVGA(
            svgaAssetPath: AssetsManager.bom100,
            height: 80.h,
            width: 80.w,
          ),
        ],
      ),
    );
  }

  String getImage(int level) {
    if (level == 1) {
      return AssetsManager.bomLv1;
    } else if (level == 2) {
      return AssetsManager.bomLv2;
    } else if (level == 3) {
      return AssetsManager.bomLv3;
    } else if (level == 4) {
      return AssetsManager.bomLv4;
    } else {
      return AssetsManager.bomLv5;
    }
  }
}
