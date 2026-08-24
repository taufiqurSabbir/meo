import 'package:general/src/core/index.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/gift_history_bloc/gift_history_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/gift_history_bloc/gift_history_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/gift_history_bloc/gift_history_state.dart';

class CollectedGifts extends StatelessWidget {
  const CollectedGifts(
      {super.key, required this.userId, required this.giftHistoryBloc});
  final String userId;
  final GiftHistoryBloc giftHistoryBloc;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GiftHistoryBloc>.value(
      value: giftHistoryBloc,
      child: BlocBuilder<GiftHistoryBloc, GiftHistoryState>(
        builder: (context, state) {
          return HandlingDataWidget(
              reqState: state.requestState,
              title: StringManager.noDataYet.tr(),
              subTitle: StringManager.pleaseTryAgine.tr(),
              onTap: () =>
                  di<GiftHistoryBloc>().add(GetGiftHistory(id: userId)),
              child: Column(children: [
                10.hBox,
                Row(
                  children: [
                    TextWidget(
                      "${StringManager.receiver.tr()} ${StringManager.giftQuantity.tr()}: ",
                      style: context.bodyMedium
                          .size(13)
                          .colorExt(ColorManager.greyTextColor),
                    ),
                    TextWidget(
                      state.giftModel?.length.toString() ?? '0',
                      style: context.bodyMedium
                          .size(14)
                          .colorExt(ColorManager.primary),
                    ),
                  ],
                ),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: state.giftModel?.length ?? 0,
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        context.paddingSymmetric(horizontal: 0, vertical: 5),
                    itemBuilder: (__, index) {
                      return Container(
                        decoration: BoxDecoration(
                          color: ColorManager.white,
                          borderRadius: 8.radius,
                          border: Border.all(
                              width: 0.6,
                              color:
                                  ColorManager.grey.withValues(alpha: (0.1))),
                          boxShadow: [
                            BoxShadow(
                              color: ColorManager.grey.withValues(alpha: (0.0)),
                              blurRadius: 1,
                              spreadRadius: 1,
                              offset: const Offset(0, 0),
                            ),
                          ],
                        ),
                        padding: context.paddingAll(5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            (state.giftModel?[index].data.img ?? '')
                                    .contains('.svga')
                                ? CacheSvgaWidget(
                                    url: EndPoints.getImage(
                                        state.giftModel?[index].data.img),
                                    boxFit: BoxFit.fill,
                                    height: 50.h,
                                    width: 50.h,
                                  )
                                : ImageViewWidget(
                                    boxFit: BoxFit.fill,
                                    height: 50.h,
                                    width: 50.h,
                                    url: state.giftModel?[index].data.img ?? '',
                                  ),
                            10.hBox,
                            Padding(
                              padding: context.paddingSymmetric(
                                horizontal: 5,
                              ),
                              child: TextWidget(
                                'x${state.giftModel?[index].num != '' ? state.giftModel![index].num : ''}',
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyMedium.size(12).colorExt(
                                    ColorManager.greyTextColor
                                        .withValues(alpha: (0.7))),
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ), /*GridView.builder(
                        shrinkWrap: true,
                        padding: context.paddingSymmetric(
                            vertical: 20),
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.giftModel?.length,
                        itemBuilder: (__, index) {
                          return Container(
                            height: 30,
                            width: 60,
                            decoration: BoxDecoration(
                                color:
                                    ColorManager.lightDarkText.withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(5.r))),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                5.hBox,
                                ImageViewWidget(
                                  boxFit: BoxFit.contain,
                                  height: 40.h,
                                  width: 40.h,
                                  url: state.giftModel?[index].data.img ?? '',
                                ),
                                5.hBox,
                                Padding(
                                  padding: context.paddingSymmetric(
                                    horizontal: 5,
                                  ),
                                  child: TextWidget(
                                    state.giftModel?[index].data.name != ''
                                        ? state.giftModel![index].data.name
                                        : StringManager.noName.tr(),
                                    overflow: TextOverflow.ellipsis,
                                    style: context.bodyMedium.bold
                                        .size(9)
                                        .colorExt(ColorManager.lightDarkText),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          mainAxisSpacing: 10.h,
                          crossAxisSpacing: 45.w,
                          childAspectRatio: 0.8,
                          crossAxisCount: 4,
                        ),
                      ),*/
              ]));
        },
      ),
    );
  }
}
