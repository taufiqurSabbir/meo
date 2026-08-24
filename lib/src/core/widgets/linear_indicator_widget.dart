import 'package:general/src/core/index.dart';

class LinearIndicatorWidget extends StatelessWidget {
  const LinearIndicatorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3.0.h,
      width: 30.w,
      child: const LinearProgressIndicator(
        backgroundColor: ColorManager.white,
        valueColor: AlwaysStoppedAnimation<Color>(
          ColorManager.pink,
        ),
      ),
    );
  }
}
