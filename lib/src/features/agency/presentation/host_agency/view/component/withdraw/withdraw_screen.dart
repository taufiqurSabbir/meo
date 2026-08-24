import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/search_manager/search_user_agency_bloc.dart';
import 'package:general/src/features/payment/presentation/view/components/dollars_view.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key, this.isMySalary = true});

  final bool isMySalary;

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  late final TextEditingController userIdController,
      agencyIdController,
      amountController;
  ValueNotifier<int> userType = ValueNotifier<int>(0);

  String selectedDate = "";
  final MyStoreBloc _myStoreBloc = di<MyStoreBloc>();

  @override
  void initState() {
    userIdController = TextEditingController();
    agencyIdController = TextEditingController();
    amountController = TextEditingController();
    selectedDate = !widget.isMySalary
        ? "${DateTime.now().year} / ${DateTime.now().month}"
        : "${DateTime.now().year} - ${DateTime.now().month}";
    if (!_myStoreBloc.state.reqState.isLoaded) {
      _myStoreBloc.add(const GetMyStoreEvent());
    }
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    userIdController.dispose();
    agencyIdController.dispose();
    amountController.dispose();
    // _dollars.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBarWidget(
        title: StringManager.withdrawal.tr(),
        titleStyle: context.bodyLarge.w600,
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pushNamed(
                    context, Routes.hostsAgencyDollarsRecordsScreen);
              },
              child: TextWidget(
                StringManager.record,
                style: context.bodyMedium
                    .size(12)
                    .w600
                    .colorExt(ColorManager.blackColor),
              ))
        ],
      ),
      body: BlocListener<ChargeDollarsForUserBloc, ChargeDollarsForUserState>(
        bloc: di<ChargeDollarsForUserBloc>(),
        listener: (context, state) {
          if (state.requestState.isLoading) {
            Methods.showToast(context, isLoading: true);
          } else if (state.requestState.isLoaded) {
            Methods.showToast(
              context,
              message: StringManager.transferSuccess.tr(),
            );
            di<MyStoreBloc>().add(const GetMyStoreEvent());
            Navigator.pop(context);
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            color: ColorManager.offWhite,
            padding: context.paddingSymmetric(horizontal: 20),
            height: ScreenUtil().screenHeight,
            width: ScreenUtil().screenWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                150.hBox,
                Align(
                  alignment: AlignmentDirectional.center,
                  child: Container(
                    width: ScreenUtil().screenWidth,
                    margin:
                        context.paddingSymmetric(horizontal: 10, vertical: 30),
                    padding: context.paddingSymmetric(vertical: 10),
                    decoration:
                        const BoxDecoration(color: ColorManager.transparent),
                    child: Column(
                      children: [
                        BlocBuilder<MyStoreBloc, MyStoreState>(
                          bloc: _myStoreBloc,
                          builder: (context, state) {
                            return TextWidget(
                              Methods()
                                  .convertToAbbreviatedString(
                                 _myStoreBloc.state.myStore!.agentUsd ?? 0
                              )
                                  .toString(),
                              //         _myStoreBloc.state.myStore!.agentUsd.toString(),
                              // '\$ ${(widget.isMySalary == true) ? _myStoreBloc.state.myStore!.userUsd.toString() : _myStoreBloc.state.myStore!.agentUsd.toString()}',
                              style: context.bodyMedium.size(30).w700,
                            );
                          },
                        ),
                        TextWidget(
                          StringManager.availableBalance.tr(),
                          style: context.bodyMedium.size(14).w700,
                        ),
                      ],
                    ),
                  ),
                ),
                30.hBox,
                TextWidget(
                  StringManager.userType_,
                  style: TextStyle(
                    fontSize: 15.sp,
                    // fontWeight: FontWeight.w600,
                  ),
                ),
                5.hBox,
                UserTypeSwitcherWidget(userType: userType),
                15.hBox,
                // const TransferNoteWidget(),
                // 15.hBox,
                Expanded(
                  child: UserTypeContentWidget(
                    userType: userType,
                    agencyIdController: agencyIdController,
                    userIdController: userIdController,
                    amountController: amountController,
                    isDollarsValue: true,
                    onPressedTransfer: () {
                      if (!di<ChargeDollarsForUserBloc>()
                          .state
                          .requestState
                          .isLoading) {
                        di<ChargeDollarsForUserBloc>().add(
                          ChargeDollarsForUserEvent(
                            id: di<SearchUserAgencyBloc>().state.param?.id ??
                                '-1',
                            type: userType.value == 1 ? "user" : "agency",
                            amount: amountController.text,
                            context: context,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

// void showTransferDialog(BuildContext context, AgencySmallParam param) {
//   TextEditingController amountController = TextEditingController();
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       amountController.clear();
//       return Dialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     UserImage(
//                       borderRadius: 50.radius,
//                       imageSize: 60.h,
//                       image: EndPoints.getImage(
//                         param.image ?? '',
//                       ),
//                     ),
//                     10.wBox,
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         ConstrainedBox(
//                           constraints: BoxConstraints(
//                             maxWidth: 170.w,
//                             minWidth: 1.w,
//                           ),
//                           child: TextWidget(
//                             '${param.name}',
//                             overflow: TextOverflow.ellipsis,
//                             style: context.bodyMedium.w600
//                                 .size(14)
//                                 .colorExt(ColorManager.textTabBar),
//                           ),
//                         ),
//                         5.hBox,
//                         IdWithCopyIcon(
//                             userId: param.id ?? '',
//                             needCopyIcon: true,
//                             isSpecial: false,
//                             specialImg: null,
//                             color: null,
//                             img: null,
//                             mainAxisAlignment: MainAxisAlignment.start,
//                             idColor:
//                                 ColorManager.black.withValues(alpha: 0.5),
//                             idStyle: context.bodyMedium
//                                 .size(11)
//                                 .w500
//                                 .colorExt(ColorManager.blackColor
//                                     .withValues(alpha: 0.5))),
//                       ],
//                     ),
//                   ],
//                 ),
//                 5.hBox,
//                 TextWidget(
//                   StringManager.theAmountOfDollars,
//                   style: context.bodyMedium.size(12).colorExt(
//                         ColorManager.blackColor.withValues(alpha: (0.45)),
//                       ),
//                 ),
//                 5.hBox,
//                 TextInputWidget(
//                   label: TextWidget(
//                     StringManager.amount.tr(),
//                     style: context.bodyLarge.colorExt(
//                       ColorManager.blackColor.withValues(alpha: (0.45)),
//                     ),
//                   ),
//                   enabledBorder: UnderlineInputBorder(
//                     borderSide: BorderSide(
//                         color: Colors.grey.withValues(alpha: (0.2))),
//                   ),
//                   focusedBorder: const UnderlineInputBorder(
//                     borderSide: BorderSide(color: Colors.green),
//                   ),
//                   errorBorder: const UnderlineInputBorder(
//                     borderSide: BorderSide(color: Colors.red),
//                   ),
//                   StringManager.amountYouWantToTransfer.tr(),
//                   controller: amountController,
//                   keyboardType: TextInputType.number,
//                   hintStyle:
//                       context.bodyMedium.size(16).colorExt(Colors.grey),
//                 ),
//                 20.hBox,
//                 Center(
//                   child: ButtonWidget(
//                     onPressed: () {
//                       if (amountController.text.isEmpty) {
//                         Methods.showToast(context,
//                             message: StringManager.pleaseEnterQuantity.tr());
//                       } else {
//                         'paramparam ${param.id}');
//                         di<ChargeDollarsForUserBloc>().add(
//                           ChargeDollarsForUserEvent(
//                             id: param.id ?? '-1',
//                             type: userType.value == 1 ? "user" : "agency",
//                             amount: amountController.text,
//                             context: context,
//                           ),
//                         );
//                       }
//                     },
//                     title: StringManager.transfer.tr(),
//                     height: 55.h,
//                     width: 200.w,
//                     elevation: 0,
//                     backgroundColor: ColorManager.primary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     },
//   );
// }
}

// This widget represents each tab
class _TabItem extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: context.paddingSymmetric(vertical: 12.0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? ColorManager.primary
                : ColorManager.transparent,
            borderRadius: 30.radius,
          ),
          child: TextWidget(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? ColorManager.white
                  : ColorManager.black.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }
}
