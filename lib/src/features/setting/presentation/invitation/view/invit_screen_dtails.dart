import 'package:share_plus/share_plus.dart';
import 'package:general/src/core/services/dynamic_link_handler.dart';
import 'package:general/src/features/setting/presentation/invitation/bloc/invite_bloc.dart';
import 'package:general/src/features/setting/presentation/invitation/view/widgets/explain_invite_card.dart';
import 'package:general/src/features/setting/presentation/invitation/view/widgets/profit_card.dart';

import '../../../../../core/index.dart';

class InviteScreenDetails extends StatefulWidget {
  const InviteScreenDetails({super.key});

  @override
  State<InviteScreenDetails> createState() => InviteScreenDetailsState();
}

class InviteScreenDetailsState extends State<InviteScreenDetails> {
  @override
  void initState() {
    if (!di<SendInviteBloc>().state.explainInviteRequest.isLoaded) {
      di<SendInviteBloc>().add(ExplainInviteEvent());
    }
    if (!di<SendInviteBloc>().state.getMyEarnInviteRequest.isLoaded) {
      di<SendInviteBloc>().add(GetMyEarnInviteEvent());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SendInviteBloc, SendInviteState>(
      bloc: di<SendInviteBloc>(),
      listener: (context, state) {
        if (state.addInviteRequest.isLoaded) {
          Methods.showToast(context, message: state.addInviteMessage);
          Navigator.pop(context);
        } else if (state.addInviteRequest.isError) {
          Methods.showToast(context,
              isError: true, message: state.addInviteMessage);
          Navigator.pop(context);
        } else if (state.addInviteRequest.isLoading) {
          Methods.showToast(context, isLoading: true);
        }
      },
      child: Scaffold(
        appBar: AppBarWidget(
          title: StringManager.invitation.tr(),
        ),
        body: Container(
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(
                AssetsManager.moneyDropping,
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: context.paddingSymmetric(horizontal: 18.w),
              child: Column(
                children: [
                  8.hBox,

                  //const InvitationCard(),
                  8.hBox,
                  const ProfitCard(),
                  8.hBox,

                  Container(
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        TextWidget(
                          StringManager.yourInvitationCode.tr(),
                          style: context.bodyMedium
                              .size(16)
                              .bold
                              .colorExt(ColorManager.blackColor)
                              .copyWith(fontFamily: 'NotoSans'),
                          textAlign: TextAlign.center,
                        ),
                        10.hBox,
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: MyDataModel.getInstance().uuid.toString(),
                              ),
                            );
                            Methods.showToast(
                              context,
                              message: StringManager.theTextHasBeenCopied.tr(),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              TextWidget(
                                MyDataModel.getInstance().uuid.toString(),
                                style: context.bodyMedium
                                    .size(20)
                                    .bold
                                    .colorExt(ColorManager.darkGreen)
                                    .copyWith(fontFamily: 'NotoSans'),
                                textAlign: TextAlign.center,
                              ),
                              5.wBox,
                              Icon(
                                Icons.copy,
                                size: 18.h,
                                color: ColorManager.darkGreen,
                              ),
                            ],
                          ),
                        ),
                        15.hBox,
                        TextWidget(
                          StringManager.invitationHint.tr(),
                          style: context.bodyMedium
                              .size(14)
                              .colorExt(ColorManager.blackColor)
                              .copyWith(fontFamily: 'NotoSans'),
                          textAlign: TextAlign.center,
                        ),
                        15.hBox,
                        ButtonWidget(
                          width: 250.w,
                          height: 50.h,
                          backgroundColor: ColorManager.primary,
                          onPressed: () async {
                            String link = await DynamicLinkHandler.instance
                                .createDynamicLink(
                              MyDataModel.getInstance().uuid.toString(),
                              'invitation_code',
                            );
                            Share.share(link);
                          },
                          title: StringManager.inviteFriends.tr(),
                        ),
                        8.hBox,
                        ButtonWidget(
                          width: 250.w,
                          height: 50.h,
                          backgroundColor: ColorManager.primary,
                          onPressed: () async {
                            final TextEditingController _inviteCodeController =
                                TextEditingController();

                            showDialog(
                              context: context,
                              builder: (ctx) {
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  title: Center(
                                    child: TextWidget(
                                      StringManager.receiveAward.tr(),
                                      style: context.bodyMedium
                                          .size(16)
                                          .bold
                                          .colorExt(ColorManager.blackColor),
                                    ),
                                  ),
                                  content: SizedBox(
                                    height: 150.h,
                                    child: Column(
                                      children: [
                                        TextWidget(
                                          StringManager.enterInvitationCode
                                              .tr(),
                                          textAlign: TextAlign.center,
                                          style: context.bodyMedium
                                              .size(16)
                                              .colorExt(
                                                  ColorManager.blackColor),
                                        ),
                                        10.hBox,
                                        TextField(
                                          controller: _inviteCodeController,
                                          decoration: InputDecoration(
                                            hintText:
                                                StringManager.enterCode.tr(),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    ButtonWidget(
                                      width: 250.w,
                                      height: 50.h,
                                      backgroundColor: ColorManager.primary,
                                      onPressed: () async {
                                        final code =
                                            _inviteCodeController.text.trim();
                                        if (code.isNotEmpty) {
                                          di<SendInviteBloc>()
                                              .add(AddInviteEvent(code: code));
                                        } else {
                                          Methods.showToast(
                                            context,
                                            isError: true,
                                            message: StringManager
                                                .enterValidCode
                                                .tr(),
                                          );
                                        }
                                      },
                                      title: StringManager.submit.tr(),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          title: StringManager.fillInInvitationCode.tr(),
                        ),
                        8.hBox,
                      ],
                    ),
                  ),
                  8.hBox,
                  const ExplainInviteCard(),
                  8.hBox,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
