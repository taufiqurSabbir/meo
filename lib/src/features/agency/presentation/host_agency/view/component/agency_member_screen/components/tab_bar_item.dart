import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';
import 'package:general/src/features/agency/presentation/host_agency/bloc/manager_information_agency/information_agency_bloc.dart';

class TabBarAgency extends StatefulWidget {
  const TabBarAgency({
    super.key,
    required this.controller,
    required this.isOwner,
  });

  final TabController? controller;
  final bool isOwner;

  @override
  State<TabBarAgency> createState() => _TabBarAgencyState();
}

class _TabBarAgencyState extends State<TabBarAgency> {
  late final ValueNotifier<int> selectedIndexNotifier;

  @override
  void initState() {
    super.initState();
    selectedIndexNotifier = ValueNotifier<int>(widget.controller!.index);
    widget.controller!.addListener(() {
      selectedIndexNotifier.value = widget.controller!.index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: selectedIndexNotifier,
      builder: (context, value, _) {
        return Row(
          children: [
            TabBar(
              controller: widget.controller,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              labelStyle:
                  context.bodyMedium.size(12).colorExt(ColorManager.blackColor),
              unselectedLabelStyle: context.bodyMedium
                  .size(10)
                  .colorExt(ColorManager.blackColor.withValues(alpha: (0.5))),
              indicator: MDIndicator(
                  indicatorColor: ColorManager.lightBlack,
                  indicatorWidth: 17.w,
                  indicatorHeight: 4.h,
                  radius: 20),
            labelPadding: context.paddingSymmetric(horizontal: 10),
              indicatorSize: TabBarIndicatorSize.label,
              dividerHeight: 0,
              tabs: [
                Text(

                  StringManager.hostCenter.tr().toUpperCase()
                  ,
                ),
                Text(
                  StringManager.public.tr().toUpperCase(),
                ),
                if (StringManager.userType[2]! ||

                    (di<InformationAgencyBloc>().state.data?.userStates ?? 0) ==
                        1)
                  Text(
                    StringManager.target.tr().toUpperCase(),
                  ),
              ],
            ),
            // Padding(
            //   padding: const EdgeInsets.symmetric(
            //       horizontal: 6),
            //   child: Stack(
            //     alignment: Alignment.topRight,
            //     children: [
            //       Center(
            //         child: Container(
            //           padding: const EdgeInsets
            //               .all(10),
            //           child:  Text(
            //             StringManager.compitations.tr().toUpperCase(),
            //             style: context.bodyMedium
            //                 .size(14)
            //                 .w700
            //                 .colorExt(ColorManager.blackColor.withValues(alpha: 0.5)),
            //           ),
            //         ),
            //       ),
            //         Positioned(
            //           top: 0,
            //           right: 0,
            //           child: Container(
            //             padding: const EdgeInsets
            //                 .symmetric(
            //                 horizontal: 6,
            //                 vertical: 2),
            //             decoration: BoxDecoration(
            //               color: Colors.red,
            //               borderRadius: BorderRadius
            //                   .circular(8),
            //             ),
            //             child: Text(
            //               StringManager.comingSoon
            //                   .tr(),
            //               style: context.bodySmall
            //                   .colorExt(
            //                   ColorManager.white)
            //                   .copyWith(
            //                   fontSize: 10),
            //             ),
            //           ),
            //         ),
            //     ],
            //   ),
            // ),
          ],
        );
      },
    );
  }
}
