

import '../../../reels_viewer/reels_viewer.dart';

class ConnectionBanner extends StatelessWidget {
  final bool isOffline;
  const ConnectionBanner({super.key, required this.isOffline});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: context.paddingZero(),
      child: Container(
        width: double.infinity,
        color: isOffline?ColorManager.grayConnction:ColorManager.backConnction,
        padding: const EdgeInsets.symmetric(vertical: 5),
        child:   Center(
          child: TextWidget(
              isOffline? StringManager.noConnection.tr():
              StringManager.backOnline.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
