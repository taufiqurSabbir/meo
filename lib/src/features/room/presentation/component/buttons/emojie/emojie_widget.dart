import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/component/buttons/emojie/emojie_page_view.dart';

class EmojieWidget extends StatelessWidget {
  final String userId;
  final String roomId;
  const EmojieWidget({required this.roomId, required this.userId, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 342.h,
      decoration:  BoxDecoration(
        color: ColorManager.black,
        borderRadius:  BorderRadius.only(topRight: Radius.circular(15.r),topLeft: Radius.circular(15.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: context.paddingOnly(start: 20, top: 20, bottom: 10),
              child: Container(
                padding:  context.paddingSymmetric(horizontal: 12,vertical: 5),
                  decoration:BoxDecoration(
                    color: ColorManager.primary,
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(20.r),left: Radius.circular(20.r)),
                  ),
                child: TextWidget(
                  StringManager.defaultText.tr(),
                  style: context.bodyMedium.bold.colorExt(ColorManager.buttonTextColor).size(14),
                ),
              ),
            ),
          Expanded(
            child: EmojiePageView(
              numberOfPages: 1,
              userId: userId,
              roomId: roomId,
            ),
          ),
        ],
      ),
    );
  }
}
