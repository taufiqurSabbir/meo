import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';
import 'package:general/src/features/agency/presentation/search_agency_screen/view/show_hosts_agency.dart';
import 'package:general/src/features/room/presentation/component/widgets/pip_widget.dart';

import '../../../../../core/widgets/id_with_copy.dart';
import '../../../agency.dart';

part 'component/agencies_body.dart';

part 'component/agencies_masters_body.dart';

part 'component/search_field_body.dart';

part 'component/search_tab_bar_body.dart';

part 'widgets/search_item_widget.dart';

class SearchForAgencyScreen extends StatefulWidget {
  const SearchForAgencyScreen({super.key});

  @override
  State<SearchForAgencyScreen> createState() => _SearchForAgencyScreenState();
}

class _SearchForAgencyScreenState extends State<SearchForAgencyScreen>
    with TickerProviderStateMixin {
  late final TextEditingController _searchController;
  late TabController _controller;
  late final ValueNotifier<String> _selectedIdNotifier;

  @override
  void initState() {
    super.initState();
    if (!di<AgencySearchBloc>().state.state.isLoaded) {
      di<AgencySearchBloc>().add(
        const FetchFixedAgencyEvent(id: ""),
      );
    }

    _controller = TabController(length: 2, vsync: this);
    _searchController = TextEditingController();
    _selectedIdNotifier = ValueNotifier<String>("");
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
    _searchController.dispose();
    _selectedIdNotifier.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalPage = BackgroundImgWidget(
      child: Scaffold(
        backgroundColor: ColorManager.transparent,
        floatingActionButton: FloatingActionButton.extended(
          elevation: 2.0,
          backgroundColor: ColorManager.primary,
          shape: RoundedRectangleBorder(borderRadius: 30.radius),
          onPressed: () =>
              di<AgencySearchBloc>().add(FetchFormListEvent(context: context)),
          label: Text(StringManager.createAgency.tr()),
          icon: const Icon(CupertinoIcons.add),
        ),
        appBar: AppBarWidget(
          backgroundColor: ColorManager.transparent,
          title: StringManager.agencies.tr(),
          titleStyle: context.bodyLarge.bold,
          actions: [
            IconButton(
              onPressed: () {
                Navigator.pushNamed(context, Routes.agencySearch);
              },
              icon: const Icon(
                CupertinoIcons.search,
                size: 20,
              ),
            ),
          ],

          // title: SizedBox(
          //   width: ScreenUtil().screenWidth,
          //   height: ScreenUtil().screenHeight * 0.07,
          //   // child: Row(
          //   //   children: [
          //   //     _SearchFieldBody(searchController: _searchController),
          //   //     TextButtonWidget(
          //   //       onTap: () {
          //   //         _searchController.text.isEmpty
          //   //             ? null
          //   //             : di<AgencySearchBloc>()
          //   //                 .add(AgencySearchEvent(id: _searchController.text));
          //   //       },
          //   //       content: StringManager.search.tr(),
          //   //       fontColor: ColorManager.primary,
          //   //       fontWeight: FontWeight.w600,
          //   //     ),
          //   //   ],
          //   // ),
          // ),
          // height: 70.h,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // _SearchTabBar(
                //   controller: _controller,
                //   titles: [
                //     StringManager.agency1.tr(),
                //     StringManager.agencyMaster.tr(),
                //   ],
                // ),
                10.hBox,

                // BannerBody(image: AssetsManager.agencyBanner),
                // 5.hBox,

                /// Agency
                _AgenciesBody(
                  selectedIdNotifier: _selectedIdNotifier,
                  isMaster: true,
                ),
                // Expanded(
                //   child: TabBarView(
                //     controller: _controller,
                //     children: [
                //       /// Agency
                //       _AgenciesBody(
                //         selectedIdNotifier: _selectedIdNotifier,
                //         isMaster: true,
                //       ),
                //
                //       /// Agency Masters
                //       _AgenciesMastersBody(
                //         selectedIdNotifier: _selectedIdNotifier,
                //       ),
                //     ],
                //   ),
                // ),
                ValueListenableBuilder(
                  valueListenable: _selectedIdNotifier,
                  builder: (context, _, child) =>
                      _selectedIdNotifier.value.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: context.paddingSymmetric(
                                  vertical: 15, horizontal: 90),
                              child: ButtonWidget(
                                height: 40.h,
                                isLoading: di<JoinToAgenciesBloc>()
                                    .state
                                    .state
                                    .isLoading,
                                onPressed: () {
                                  di<JoinToAgenciesBloc>().add(
                                    JoinToAgencyEvent(
                                      agencyId: _selectedIdNotifier.value,
                                      context: context,
                                    ),
                                  );
                                },
                                title: StringManager.join.tr(),
                              ),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (Platform.isAndroid) {
      return PipWidget(
        normalPage: normalPage,
      );
    } else {
      return normalPage;
    }
  }
}
