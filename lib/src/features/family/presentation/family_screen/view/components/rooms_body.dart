part of '../family_screen.dart';

class _RoomsBody extends StatelessWidget {
  const _RoomsBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FamilyRoomBloc, FamilyRoomState>(
      bloc: di<FamilyRoomBloc>(),
      builder: (context, state) {
        return HandlingDataWidget(
          reqState: state.reqState,
          title: StringManager.noRooms.tr(),
          subTitle: StringManager.noRoomsMsg.tr(),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            removeLeft: true,
            removeBottom: true,
            removeRight: true,
            child: ListView.separated(
              padding: context.paddingZero(),
              itemCount: state.data?.length ?? 0,
              itemBuilder: (context, index) {
                return MultiTapCard(
                  onTap: () {
                    Methods().checkIfRoomHasPassword(
                      context: context,
                      roomData: state.data![index],
                    );
                  },
                  child: CardLiveWidget(
                    roomEntity: state.data![index],
                    index: index,
                    isFamily: true,
                  ),
                );
              },
              separatorBuilder: (context, index) => 10.hBox,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
            ),
          ),
        );
      },
    );
  }
}
