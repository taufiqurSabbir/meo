part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class PickImageBody extends StatelessWidget {
  const PickImageBody({super.key, required this.bloc});

  final AddInformationBloc bloc;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddInformationBloc, AddInformationState>(
      bloc: bloc,
      builder: (context, state) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: ColorManager.white,
            borderRadius: 10.radius,
          ),
          padding: context.paddingSymmetric(horizontal: 10, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              TextWidget(
                StringManager.screenshot.tr(),
                style: context.bodyMedium.w600,
              ),
              10.hBox,
              InkWell(
                onTap: () => bloc.add(PickImageEvent(image: state.image)),
                // child: _decoration(context),
                child: Container(
                    height: 100.h,
                    width: 100.w,
                    decoration: BoxDecoration(
                      color: ColorManager.lightGrey,
                      image: bloc.state.image != null
                          ? DecorationImage(
                              fit: BoxFit.cover,
                              image: FileImage(
                                bloc.state.image ?? File(''),
                              ),
                            )
                          : null,
                      borderRadius: 10.radius,
                    ),
                    child: bloc.state.image == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Image.asset(
                              //   AssetsManager.addImageIcon,
                              //   fit: BoxFit.none,
                              //   scale: 2.5,
                              //   color: ColorManager.grey,
                              // ),
                              5.hBox,
                              TextWidget(
                                StringManager.screenshot.tr(),
                                style: context.bodyMedium.bold
                                    .colorExt(ColorManager.greyTextColor)
                                    .copyWith(fontSize: 14.sp),
                              ),
                            ],
                          )
                        : const SizedBox()),
              ),
            ],
          ),
        );
      },
    );
  }

  // DottedBorder _decoration(BuildContext context) {
  //   return DottedBorder(
  //     borderType: BorderType.RRect,
  //     dashPattern: const [7, 7, 7, 7],
  //     strokeWidth: 2,
  //     radius: const Radius.circular(12),
  //     color: ColorManager.primary.withOpacity(0.3),
  //     borderPadding: EdgeInsets.zero,
  //     stackFit: StackFit.passthrough,
  //     child: Container(
  //         height: 120.h,
  //         width: double.infinity,
  //         decoration: BoxDecoration(
  //           image: bloc.state.image != null
  //               ? DecorationImage(
  //                   fit: BoxFit.cover,
  //                   image: FileImage(
  //                     bloc.state.image ?? File(''),
  //                   ),
  //                 )
  //               : null,
  //           borderRadius: 10.radius,
  //         ),
  //         child: bloc.state.image == null
  //             ? Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Icon(
  //                     Icons.add,
  //                     color: ColorManager.textTabBar,
  //                     size: 40.r,
  //                   ),
  //                   10.hBox,
  //                   TextWidget(
  //                     StringManager.uploadYourPicture.tr(),
  //                     style: context.bodyMedium.bold
  //                         .colorExt(ColorManager.textTabBar)
  //                         .copyWith(fontSize: 14.sp),
  //                   ),
  //                 ],
  //               )
  //             : const SizedBox()),
  //   );
  // }
}
