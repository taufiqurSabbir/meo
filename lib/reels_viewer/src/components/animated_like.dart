part of 'package:general/reels_viewer/src/reels_viewer.dart';


class _AnimatedLikeWidget extends StatelessWidget {
  const _AnimatedLikeWidget({
    required this.likeHeight,
    required this.likeWidth,

  });
  final double? likeHeight;
  final double? likeWidth;


  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      height: likeHeight,
      width: likeWidth,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeInOut,
      child: Image.asset(
        AssetsManager.reelsLiked,
        color: Colors.red,
        width: likeWidth,
        height: likeHeight,
      ),
    );
  }
}