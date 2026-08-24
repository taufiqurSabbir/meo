import 'package:general/src/core/index.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:url_launcher/url_launcher.dart';

class AlertBannerBody extends StatelessWidget {
  const AlertBannerBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        color: ColorManager.redIndicator,
        child: InkWell(
          onTap: () async {
            final Uri url = Uri.parse("https://utdsoftware.com/en/demo/5348");
            if (await canLaunchUrl(url)) {
              await launchUrl(
                url,
                mode: LaunchMode.externalApplication,
              );
            } else {
              debugPrint("Could not launch $url");
            }
          },
          child: Center(
            child: TextScroll(
              StringManager.waterMark.tr(),
              velocity: const Velocity(
                pixelsPerSecond: Offset(50, 0),
              ),
               textDirection : Methods().getAppLanguage(context) == "en"
                ? TextDirection.ltr : TextDirection.rtl,
                
              pauseBetween: const Duration(milliseconds: 1000),
              style: context.bodyMedium.size(14).colorExt(ColorManager.whiteColor).copyWith(decoration: TextDecoration.none,
                height: 2.35.h)
            ),
          ),
        ),
      ),
    );
  }
}
