import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room_live/compnents/beauty_effects/zego_beauty_effect_sheet.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import '../../../../room/presentation/theme/view/theme_dialog.dart';

class ActionMenu extends StatefulWidget {
  const ActionMenu({
    super.key,
  });

  @override
  State<ActionMenu> createState() => _ActionMenuState();
}

class _ActionMenuState extends State<ActionMenu> {
  bool isExpanded = false;

  // bool isCameraOn = true;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: MainController.mutedVideoUsers,
      builder: (context, value, child) {
        bool isCameraOn = !value.contains(MyDataModel.getInstance().id);
        List<_MenuItem> items = [
          /// Flip / Theme share the same slot
          _MenuItem(
            isCameraOn ? Icons.flip_camera_android : Icons.brightness_6,
            isCameraOn ? "Flip" : "Theme",
            () async {
              if (isCameraOn) {
                MainController.isFrontCamera.value =
                    !MainController.isFrontCamera.value;
                MainController.isFrontCamera.notifyListeners();
                ZegoExpressEngine.instance
                    .useFrontCamera(MainController.isFrontCamera.value);
                // if (MainController.type == "agora") {
                //   await AgoraVideoController.engine.switchCamera();
                // } else {
                //   ZegoExpressEngine.instance
                //       .useFrontCamera(MainController.isFrontCamera.value);
                // }
                if (MainController.isFrontCamera.value) {
                  // Mirror for front camera (like a mirror)
                  await ZegoExpressEngine.instance.setVideoMirrorMode(
                    ZegoVideoMirrorMode
                        .BothMirror, // Mirrors both preview and publish
                  );
                } else {
                  // No mirror for back camera (normal view)
                  await ZegoExpressEngine.instance.setVideoMirrorMode(
                    ZegoVideoMirrorMode.NoMirror,
                  );
                }
              } else {
                bottomDailog(
                  context: context,
                  widget: ThemePage(
                    ownerId: MyDataModel.getInstance().id.toString(),
                  ),
                );
              }
            },
          ),

          if (ConstantsManager.hasFilter)
            _MenuItem(Icons.face_retouching_natural, "Beauty", () {
              showBeautyEffectSheet(context);
              debugPrint("Beauty pressed");
            }),
          _MenuItem(Icons.auto_awesome, "Magic", () {
            debugPrint("Magic pressed");
          }),
          _MenuItem(Icons.school, "Academy", () {
            debugPrint("Academy pressed");
          }),

          /// Collapse / Expand toggle
          _MenuItem(
            isExpanded ? Icons.expand_less : Icons.expand_more,
            isExpanded ? "Collapse" : "Expand",
            () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
          ),
        ];

        // expanded menu items
        if (isExpanded) {
          items.addAll([
            _MenuItem(
              isCameraOn ? Icons.camera_alt : Icons.no_photography,
              "Camera",
              () {
                MainController()
                    .toggleCamera(MyDataModel.getInstance().id ?? -1);

                setState(() {
                  isCameraOn = !isCameraOn;
                });
              },
            ),
            _MenuItem(Icons.event, "Events", () {
              debugPrint("Events pressed");
            }),
            _MenuItem(Icons.share, "Share", () {
              debugPrint("Share pressed");
            }),
            _MenuItem(Icons.settings, "Settings", () {
              debugPrint("Settings pressed");
            }),
          ]);
        }
        return Container(
          width: ScreenUtil().screenWidth,
          padding: context.paddingSymmetric(horizontal: 40),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 5,
            mainAxisSpacing: 5,
            childAspectRatio: 0.9,
            crossAxisSpacing: 5,
            children: items.map((e) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      e.icon,
                      size: 20,
                      color: Colors.white,
                    ),
                    onPressed: e.onTap,
                  ),
                  Text(
                    e.label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  _MenuItem(this.icon, this.label, this.onTap);
}
