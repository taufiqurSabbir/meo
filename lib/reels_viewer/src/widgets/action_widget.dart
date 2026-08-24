
part of 'package:general/reels_viewer/src/reels_viewer.dart';

class _ReelsActionWidget extends StatelessWidget {
  const _ReelsActionWidget({
    required this.onTap,
    required this.image,
    required this.color,
    required this.size,
  });

  final VoidCallback onTap;
  final String image;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingOnly(end: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: onTap,
            onDoubleTap: onTap,
            child: Container(
              color: ColorManager.transparent,
              child: Image.asset(
                image,
                color: color,
                height: size,
                width: size,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

