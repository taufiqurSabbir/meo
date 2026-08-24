import 'package:general/src/core/index.dart';

class TimeWidget extends StatefulWidget {
  final ValueChanged<String> onSelected;
  const TimeWidget({super.key, required this.onSelected});

  @override
  State<TimeWidget> createState() => _TimeWidgetState();
}

class _TimeWidgetState extends State<TimeWidget> {
  final List<String> global = [
    StringManager.fiveMin.tr(),
    StringManager.fiftyMin.tr(),
    StringManager.thirtyMin.tr(),
    StringManager.sixtyMin.tr(),
    StringManager.twenyFourMin.tr()
  ];
  String? selectedValue;
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        15.hBox,
        GridView.builder(
          itemCount: global.length,
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisSpacing: 10,
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            childAspectRatio: 2.3,
          ),
          itemBuilder: (context, index) {
            return ButtonWidget(
              title: global[index].tr(),
              height: 30,
              titleColor: selectedIndex == index
                  ? ColorManager.white
                  : ColorManager.primary,
              backgroundColor: selectedIndex == index
                  ? ColorManager.primary
                  : ColorManager.transparent,
              borderColor: ColorManager.primary,
              onPressed: () {
                setState(() {
                  selectedValue = global[index];
                  widget.onSelected.call(global[index]);
                  selectedIndex = index;
                });
              },
            );
          },
        ),
      ],
    );
  }
}
