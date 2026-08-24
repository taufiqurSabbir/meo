part of '../component/music_widget.dart';

class _CustomButtonController extends StatelessWidget {
  const _CustomButtonController({this.onTap,this.scale,required this.image});

final void Function()? onTap;
final double? scale;
final String? image;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Image.asset(
        image??'',
        scale: scale,
      ),
    );
  }
}
