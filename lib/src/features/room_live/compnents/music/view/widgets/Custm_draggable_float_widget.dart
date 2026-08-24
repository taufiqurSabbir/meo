import 'package:general/src/core/index.dart';
import 'package:awesome_ripple_animation/awesome_ripple_animation.dart';
import 'package:draggable_float_widget/draggable_float_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_event.dart';
import '../componantes/dialog_widget.dart';

class CustmDraggableFloatSingleLiveWidget extends StatefulWidget {
  const CustmDraggableFloatSingleLiveWidget({super.key});

  @override
  State<CustmDraggableFloatSingleLiveWidget> createState() =>
      _CustmDraggableFloatSingleLiveWidgetState();
}

class _CustmDraggableFloatSingleLiveWidgetState
    extends State<CustmDraggableFloatSingleLiveWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  late final bool isAudio;
  late final dynamic bloc;

  @override
  void initState() {
    super.initState();
    bloc = di<MusicSingleLiveBloc>();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    bloc.stream.listen((state) {
      if (!mounted) return;

      if (state.isPlayingSongInnerDialogUi) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    });
  }

  @override
  void dispose() {
    //  _rotationController.stop();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableFloatWidget(
      config: DraggableFloatWidgetBaseConfig(
        initPositionYInTop: false,
        initPositionYMarginBorder: ScreenUtil().screenHeight - 300,
        borderTopContainTopBar: true,
        borderBottom: 30,
      ),
      onTap: () {
        showDialog(
          context: context,
          builder: (_) {
            return const Dialog(
              backgroundColor: ColorManager.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 10),
              child: MusicDialog(),
            );
          },
        );
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: 30.radius,
            child: RippleAnimation(
              repeat: true,
              color: ColorManager.gold,
              minRadius: 30,
              ripplesCount: 6,
              size: Size(60.w, 60.h),
              child: RotationTransition(
                turns: _rotationController,
                child: Container(
                  height: 70.h,
                  width: 70.w,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: 70.radius,
                    image: DecorationImage(
                      fit: BoxFit.fitWidth,
                      image: AssetImage(
                        AssetsManager.music,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: GestureDetector(
              onTap: () {
                _rotationController.dispose();
                bloc.add(const DestroyMusicListEvent());
              },
              child: Container(
                decoration: BoxDecoration(
                  color: ColorManager.black.withOpacity(0.5),
                  borderRadius: 20.radius,
                ),
                padding: context.paddingAll(4),
                child: Icon(
                  CupertinoIcons.clear,
                  color: Colors.white,
                  size: 14.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
