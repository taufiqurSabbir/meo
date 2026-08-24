import 'package:general/src/features/setting/presentation/invitation/bloc/invite_bloc.dart';

import '../../../../../../core/index.dart';

class ExplainInviteCard extends StatelessWidget {
  const ExplainInviteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ScreenUtil().screenWidth,
      margin: EdgeInsets.symmetric(
        vertical: 10.h,
      ),
      padding: EdgeInsets.all(15.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorManager.mainColor,
            Colors.white.withValues(alpha: (0.8)),
            Colors.white.withValues(alpha: (0.9)),
            Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25.r),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: StringManager.howToGainFreeCoins.tr(),
              style: context.bodyMedium
                  .size(14)
                  .colorExt(ColorManager.blackColor)
                  .copyWith(fontFamily: 'NotoSans'),
              children: <TextSpan>[
                TextSpan(
                  text: StringManager.freeCoins.tr(),
                  style: context.bodyMedium
                      .size(16)
                      .bold
                      .colorExt(
                        ColorManager.darkGreen,
                      )
                      .copyWith(fontFamily: 'NotoSans'),
                ),
              ],
            ),
          ),
          BlocBuilder<SendInviteBloc, SendInviteState>(
            bloc: di<SendInviteBloc>(),
            builder: (context, state) {
              
              return HandlingDataWidget(
                reqState: state.explainInviteRequest,
                title: '',
                subTitle: '',
                child: TextWidget(
                  
                  style: context.bodyMedium
                      .size(15)
                      .w400
                      .colorExt(ColorManager.blackColor)
                      .copyWith(fontFamily: 'NotoSans'),
                  state.explainInviteSuccess.toString(),
                  isTranslate: false,
                  textAlign: TextAlign.start,
                  overflow: TextOverflow.fade,
                ),
              );
            },
          )
        ],
      ),
    );
  }
}
