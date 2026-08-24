import 'dart:ui';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/home/home.dart';
import 'package:general/src/features/home/presentation/home/bloc/home_manager/home_bloc.dart';

class EndedLiveScreen extends StatelessWidget {
  final RoomEntity roomEntity;
  const EndedLiveScreen({required this.roomEntity, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image with Blur
            ImageViewWidget(
              url: roomEntity.roomBackground ?? '',
              boxFit: BoxFit.cover,
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
            // Center Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipOval(
                    child: ImageViewWidget(
                      url: roomEntity.cover ?? '',
                      boxFit: BoxFit.cover,
                      width: 120,
                      height: 120,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    roomEntity.name ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12.5),
                  Text(
                    "Live has ended",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ButtonWidget(
                    title: "Go Back",
                    radius: 4,
                    backgroundColor: ColorManager.redAccount,
                    padding: context.paddingSymmetric(
                        horizontal: ScreenUtil().screenWidth / 5.0),
                    onPressed: () {
                      di<HomeBloc>().add(const FetchLiveRoomsEvent(
                        isFirstPage: true,
                      ));
                      di<HomeBloc>()
                          .add(const ChangeCurrentIndexEvent(currentIndex: 2));

                      navKey.currentContext?.pushNamedAndRemoveUntil(
                        Routes.layout,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
