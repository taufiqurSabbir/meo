import 'package:general/src/core/index.dart';


class IndicatorRowWidget extends StatelessWidget {
  const IndicatorRowWidget({
    super.key,
    this.onTap,
    required this.title,
  });

  final VoidCallback? onTap;
  final String title;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [

          TextWidget(
            title,
            style: context.bodyMedium.size(13).w600
          ),
          const Spacer(),
          if (onTap != null) ...[
            // TextWidget(
            //   StringManager.more,
            //   style: TextStyle(
            //       fontSize: 15.sp, ),
            // ),
            Icon(
              Icons.arrow_forward_ios,
              size: 15.w,
            ),
          ],
        ],
      ),
    );
  }
}
