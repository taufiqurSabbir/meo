import 'package:general/src/core/index.dart';

class ToggleGenderWidget extends StatelessWidget {
  const ToggleGenderWidget({
    super.key,
    required this.image,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String image, title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ButtonWidget(
        title: Row(
          children: [
            SvgPicture.asset(
              image,
              height: 27.5.h,
              width: 27.5.w,
              colorFilter: ColorFilter.mode(
                isSelected ? ColorManager.white : ColorManager.primary,
                BlendMode.srcIn,
              ),
            ),
            5.wBox,
            TextWidget(
              title,
              style: context.bodyLarge.colorExt(
                isSelected ? ColorManager.whiteColor : ColorManager.primary,
              ),
            ),
          ],
        ),
        backgroundColor: isSelected
            ? ColorManager.primary
            : ColorManager.black,
        onPressed: onTap,
      ),
    );
  }
}
