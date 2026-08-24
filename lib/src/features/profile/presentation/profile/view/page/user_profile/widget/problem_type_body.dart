part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class ProblemTypeBody extends StatelessWidget {
  final FeedbackBloc bloc;

  const ProblemTypeBody({super.key, required this.bloc});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackBloc, FeedBackState>(
      bloc: bloc,
      builder: (context, state) {
        return SizedBox(
          height: 100.h,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 4.2),
            padding: EdgeInsets.zero,
            itemCount: state.problemTypes.length,
            itemBuilder: (context, index) {
              final problemType = bloc.state.problemTypes[index].tr();
              final isSelected = bloc.state.selectedProblem.tr() == problemType;
              return GestureDetector(
                onTap: () {
                  bloc.add(
                    SelectProblemTypeEvent(
                      problemType: problemType,
                    ),
                  );
                },
                child: Row(
                  children: [
                    Transform.scale(
                      scale: 0.8,
                      child: Checkbox(
                        activeColor: ColorManager.primary,
                        checkColor: ColorManager.white,
                        value: isSelected,
                        onChanged: (value) {
                          bloc.add(
                            SelectProblemTypeEvent(
                              problemType: problemType,
                            ),
                          );
                        },
                        fillColor: WidgetStateProperty.all<Color>(
                            isSelected
                                ? ColorManager.primary
                                : ColorManager.offWhite),
                        side: BorderSide(
                            color: ColorManager.grey2.withValues(alpha: (0.2 ))),
                      ),
                    ),
                    TextWidget(
                     problemType,
                      style: context.bodyMedium.colorExt(
                          isSelected
                              ? ColorManager.primary
                              : ColorManager.blackColor),
                    ),
                  ],
                ),
              );
            },
          ),
        );

    /*    GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.h,
              childAspectRatio: 4.5.w,
            ),
            itemCount: state.problemTypes.length,
            itemBuilder: (context, index) {
              final problemType = bloc.state.problemTypes[index].tr();
              final isSelected = bloc.state.selectedProblem.tr() == problemType;
              return GestureDetector(
                onTap: () {
                  bloc.add(
                    SelectProblemTypeEvent(
                      problemType: problemType,
                    ),
                  );
                },
                child: Container(
                  // width: MediaQuery.sizeOf(context).width * 0.265,
                  padding: context.paddingSymmetric(
                      vertical: 8.h, horizontal: 3.0.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.r),
                    color: isSelected
                        ? ColorManager.secondaryColor
                        : ColorManager.white,
                  ),
                  child: Center(
                    child: TextWidget(
                      textAlign: TextAlign.center,
                      problemType,
                      style: context.bodySmall.w400
                          .colorExt(
                            isSelected
                                ? ColorManager.white
                                : ColorManager.lightDarkText,
                          )
                          .copyWith(fontSize: 11.sp),
                    ),
                  ),
                ),
              );
            });*/
      },
    );
  }
}
