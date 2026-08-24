import 'package:general/src/core/widgets/on_multiable_tab.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/chats/presentation/friends/view/friends_page.dart';
import 'package:general/src/features/home/presentation/search_screen/bloc/search_manager/search_bloc.dart';
import 'package:general/src/features/home/presentation/search_screen/bloc/search_manager/search_states.dart';
import 'package:general/src/features/home/presentation/search_screen/components/search_user_row.dart';

import '../../../../../core/widgets/md_indicator.dart';
import '../../../../games/games.dart';
import '../bloc/search_manager/search_events.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();
  late final TabController _controller;
  final _bloc = di<SearchBloc>();

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: 2, vsync: this);
    _controller.addListener(() {
      _bloc.add(ChangeCurrentIndexEvent(currentIndex: _controller.index));
    });
  }

  @override
  void dispose() {
    controller.dispose();
    _controller.dispose();
    super.dispose();
    _bloc.add(const SearchEvent(keyWord: ''));
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundImgWidget(
      resize: false,
      child: Scaffold(
        backgroundColor: ColorManager.transparent,
        appBar: AppBarWidget(
          height: 60.h,
          backgroundColor: ColorManager.transparent,
          title: CustomSearchBar(
            onEditingComplete: () {},
            controller: controller,
            onSubmit: (str) {},
            onChanged: (str) {
              if ((str ?? '').isNotEmpty) {
                di<SearchBloc>().add(SearchEvent(keyWord: str ?? ''));
              } else {
                _bloc.add(const SearchEvent(keyWord: ''));
              }
            },
            onPress: () {},
          ),
          titleStyle: context.titleLarge.w600
              .copyWith(fontFamily: StringManager.fontFamily),
        ),
        body: BlocBuilder<SearchBloc, SearchStates>(
            bloc: di<SearchBloc>(),
            builder: (context, state) {
              return DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    TabBar(
                      overlayColor: WidgetStateColor.transparent,
                      indicatorSize: TabBarIndicatorSize.label,
                      isScrollable: false,
                      tabAlignment: TabAlignment.fill,
                      dividerHeight: 0,
                      indicator: MDIndicator(
                        indicatorColor: ColorManager.headerColor,
                        indicatorWidth: 17.0.w,
                        indicatorHeight: 4.h,
                        radius: 20,
                      ),
                      controller: _controller,
                      labelPadding: context.paddingOnly(end: 10),
                      unselectedLabelStyle: context.bodyLarge.w500
                          .colorExt(
                              ColorManager.headerColor.withValues(alpha: (0.5)))
                          .size(16),
                      labelStyle: context.bodyLarge.w600
                          .colorExt(
                              ColorManager.headerColor)
                          .size(16),
                      tabs: [
                        Text(StringManager.user.tr()),
                        Text(StringManager.room.tr()),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _controller,
                        children: [
                          HandlingDataWidget(
                            reqState: state.reqState,
                            title: '',
                            subTitle: '',
                            child: ListView.builder(
                              padding: context.paddingAll(10),
                              itemCount: state.data?.users.length ?? 0,
                              itemBuilder: (context, index) {
                                if (state.data?.users != null) {
                                  if (state.data?.users.isNotEmpty == true) {
                                    return SearchUserRow(
                                      user: state.data?.users[index] ??
                                          const UserEntity(),
                                      endIcon: Icon(
                                        Icons.arrow_forward_ios,
                                        color: ColorManager.black
                                            .withValues(alpha: (0.5)),
                                        size: 15,
                                      ),
                                    );
                                  }
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          HandlingDataWidget(
                            reqState: state.reqState,
                            subTitle: "",
                            title: "",
                            child: ListView.separated(
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: 10.h),
                              padding: context.paddingAll(15),
                              itemCount: state.data?.rooms?.length ?? 0,
                              itemBuilder: (context, index) {
                                if (state.data?.rooms != null) {
                                  if (state.data?.rooms?.isNotEmpty == true) {
                                    return MultiTapCard(
                                      onTap: () {
                                        Methods().checkIfRoomHasPassword(
                                          context: context,
                                          isLive: state.data?.rooms?[index].roomType == "live",
                                          roomData: state.data?.rooms?[index] ??
                                              const RoomEntity(),
                                        );
                                      },
                                      child: CardLiveWidget(
                                        index: index,
                                        isRoomSearch: true,
                                        roomEntity: state.data?.rooms?[index] ??
                                            const RoomEntity(),
                                      ),
                                    );
                                  }
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
      ),
    );
  }
}
