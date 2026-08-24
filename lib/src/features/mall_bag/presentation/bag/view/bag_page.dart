import 'dart:io';

import 'package:general/src/core/cache/alpha_cache_manager.dart';
import 'package:general/src/core/cache/image_cache_manager.dart';
import 'package:general/src/core/cache/svga_cache_manager.dart';
import 'package:general/src/core/cache/vap_cache_manager.dart';
import 'package:general/src/core/cache/video_cache_manager.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/mall_bag/mall_bag.dart';
import 'package:general/src/features/mall_bag/presentation/bag/view/widgets/send_bottom_sheet.dart';
import 'package:general/src/features/room/presentation/component/widgets/pip_widget.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../../core/widgets/md_indicator.dart';
import '../../component/custom_model_bottom_sheet.dart';

part '../view/components/bag_tab_bar.dart';

part '../view/components/bag_tab_bar_view.dart';

part '../view/widgets/bag_product_item.dart';

class BagPage extends StatefulWidget {
  const BagPage({super.key});

  @override
  State<BagPage> createState() => _BagPageState();
}

class _BagPageState extends State<BagPage> with TickerProviderStateMixin {
  late TabController controller;
  late ValueNotifier<int> valueListenable;
  final MyBagBloc _bloc = di<MyBagBloc>();

  @override
  void initState() {
    super.initState();
    valueListenable = ValueNotifier<int>(0);
    controller = TabController(length: 5, vsync: this);
    if (_bloc.state.bubbleBagRequest != RequestState.loaded &&
        controller.index == 0) {
      _bloc.add(const GetBubbleBackPackMyBagEvent(isLoading: true));
    }
    controller.addListener(
      () {
        di<MyBagBloc>().add(ChangeAppBarUIEvent(index: controller.index));

        if (_bloc.state.frameBagRequest != RequestState.loaded &&
            controller.index == 1) {
          _bloc.add(const GetFramesMyBagEvent(isLoading: true));
        }
        if (_bloc.state.carBagRequest != RequestState.loaded &&
            controller.index == 2) {
          _bloc.add(const GetEntrieMyBagEvent(isLoading: true));
        }
        if (_bloc.state.bubbleBagRequest != RequestState.loaded &&
            controller.index == 0) {
          _bloc.add(const GetBubbleBackPackMyBagEvent(isLoading: true));
        }
        if (_bloc.state.emojisBagRequest != RequestState.loaded &&
            controller.index == 3) {
          _bloc.add(const GetSpecialIdMyBagEvent(isLoading: true));
        }
        if (_bloc.state.profileFrameRequest != RequestState.loaded &&
            controller.index == 4) {
          _bloc.add(const GetProfileFrameMyBagEvent(isLoading: true));
        }

        valueListenable.value++;
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    valueListenable.value = 0;
    di<MyBagBloc>().add(const ChangeAppBarUIEvent(index: 0));
    di<MyBagBloc>().add(const SelectBagItemEvent(selectedItem: null));

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalPage = BlocBuilder<UseUnUseBloc, UseUnUseState>(
      bloc: di<UseUnUseBloc>(),
      builder: (context, state) {
        return BlocBuilder<MyBagBloc, MyBagState>(
          bloc: _bloc,
          builder: (context, state) {
            return Scaffold(
              backgroundColor: ColorManager.offWhite,
              appBar: AppBarWidget(
                backgroundColor: ColorManager.white,
                title: StringManager.mine.tr(),
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    BagTabBar(controller: controller),
                    5.hBox,
                    Expanded(
                      child: TabBarView(
                        controller: controller,
                        children: [
                          HandlingDataWidget(
                            needLoadingWidget: true,
                            reqState: state.bubbleBagRequest,
                            title: StringManager.titleEmptyBubbles.tr(),
                            subTitle: StringManager.subEmptyBubbles.tr(),
                            onTap: () =>
                                _bloc.add(const GetBubbleBackPackMyBagEvent()),
                            child: BagTabBarView(
                              bagList: state.bubblesBag,
                              selectedItem: state.selectedItemBubble,
                              tabType: MallOrBagType.bubble,
                              isLoading: state.bubbleBagRequest.isLoading,
                            ),
                          ),
                          HandlingDataWidget(
                            needLoadingWidget: true,
                            reqState: state.frameBagRequest,
                            title: StringManager.titleEmptyFrame.tr(),
                            subTitle: StringManager.subEmptyFrame.tr(),
                            onTap: () => _bloc.add(const GetFramesMyBagEvent()),
                            child: BagTabBarView(
                              bagList: state.framesBag,
                              tabType: MallOrBagType.frame,
                              selectedItem: state.selectedItemFrame,
                              isLoading: state.frameBagRequest.isLoading,
                            ),
                          ),
                          HandlingDataWidget(
                            needLoadingWidget: true,
                            reqState: state.carBagRequest,
                            title: StringManager.titleEmptyCar.tr(),
                            subTitle: StringManager.subEmptyCar.tr(),
                            onTap: () => _bloc.add(const GetEntrieMyBagEvent()),
                            child: BagTabBarView(
                              bagList: state.carsBag,
                              tabType: MallOrBagType.intro,
                              selectedItem: state.selectedItemIntro,
                              isLoading: state.carBagRequest.isLoading,
                            ),
                          ),
                          HandlingDataWidget(
                            needLoadingWidget: true,
                            reqState: state.emojisBagRequest,
                            title: StringManager.tittleEmptyProfileFrame.tr(),
                            subTitle:
                                StringManager.subTittleEmptyProfileFrame.tr(),
                            onTap: () =>
                                _bloc.add(const GetSpecialIdMyBagEvent()),
                            child: BagTabBarView(
                              bagList: state.emojisBag,
                              selectedItem: state.selectedItemSpecialId,
                              tabType: MallOrBagType.specialId,
                              isLoading: state.emojisBagRequest.isLoading,
                            ),
                          ),
                          HandlingDataWidget(
                            needLoadingWidget: true,
                            reqState: state.profileFrameRequest,
                            title: StringManager.tittleEmptyProfileFrame.tr(),
                            subTitle:
                                StringManager.subTittleEmptyProfileFrame.tr(),
                            onTap: () =>
                                _bloc.add(const GetSpecialIdMyBagEvent()),
                            child: BagTabBarView(
                              bagList: state.profileFrames,
                              selectedItem: state.selectedItemProfileFrame,
                              tabType: MallOrBagType.profileFrame,
                              isLoading: state.profileFrameRequest.isLoading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
