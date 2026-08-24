import '../../../../../../core/index.dart';

class SeenWidget extends StatefulWidget {
  final String seen;

  const SeenWidget({super.key, required this.seen});

  @override
  State<SeenWidget> createState() => _SeenWidgetState();
}

class _SeenWidgetState extends State<SeenWidget> {
  @override
  Widget build(BuildContext context) {
    switch (widget.seen){
      case "sended":
        return Icon(
          Icons.check,
          size: 18.h,
          color: ColorManager.grey,
        );
      case "received":
        return Icon(
          Icons.done_all,
          size: 18.h,
          color: ColorManager.primary,
        );
      default:
        return Icon(
          Icons.done_all,
          size: 18.h,
          color: ColorManager.primary,
        );
    }
  }
}
