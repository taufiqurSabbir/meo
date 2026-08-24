

import 'package:general/src/core/index.dart';

class EmptyWidget extends StatelessWidget{
  final String title;
  const EmptyWidget({required this.title,super.key});

  @override
  Widget build(BuildContext context) {
return SizedBox(
    height: ScreenUtil().screenHeight * 0.7,
    child: Center(
        child: TextWidget(
          title,
          style: context.bodyMedium.size(17).colorExt(ColorManager.primary).bold
        )));
  }

}