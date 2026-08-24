part of 'package:general/src/features/agency/presentation/charge_agency/view/component/details_charge_agency/view/details_charge_agency_screen.dart';

class _TabBarViewBody extends StatelessWidget {
  const _TabBarViewBody({
    this.data,
    required this.scrollController,
    required this.type,
  });

  final List<DetailsChargeAgencyModel>? data;
  final ScrollController scrollController;
  final bool type;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ColorManager.primary,
      backgroundColor: ColorManager.white,
      onRefresh: () async {
        final bloc = di<GetChargeAgencyDetailsBloc>();
        if (type) {
          bloc.add(const ClearDataReceiverEvent());
          bloc.add(const GetChargeAgencyDetailsReceiverEvent());
        } else {
          bloc.add(const ClearDataSenderEvent());
          bloc.add(const GetChargeAgencyDetailsSenderEvent());
        }
      },
      child: ListView.builder(
        padding: context.paddingSymmetric(horizontal: 0, vertical: 5),
        controller: scrollController,
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: data?.length ?? 0,
        itemBuilder: (context, index) {
          return _CustomRowData(
            uuid: type == true
                ? (data?[index].senderEntity?.uuid ?? "").toString()
                : (data?[index].receiverEntity?.uuid ?? "").toString(),
            id: type == true
                ? (data?[index].senderEntity?.id ?? "").toString()
                : (data?[index].receiverEntity?.id ?? "").toString(),
            imageColorEntity: type == true
                ? (data?[index].senderEntity?.imageColorEntity)
                : (data?[index].receiverEntity?.imageColorEntity),
            idImage: type == true
                ? (data?[index].senderEntity?.idImage ?? "").toString()
                : (data?[index].receiverEntity?.idImage ?? "").toString(),
            coloredName: type == true
                ? (data?[index].senderEntity?.colorNamed ?? "").toString()
                : (data?[index].receiverEntity?.colorNamed ?? "").toString(),
            img: type == true
                ? (data?[index].senderEntity?.img ?? "")
                : (data?[index].receiverEntity?.img ?? ""),
            name: type == true
                ? (data?[index].senderEntity?.name ?? "")
                : (data?[index].receiverEntity?.name ?? ""),
            date: data?[index].time ?? "",
            value: data?[index].value ?? 0,
            stringValue: data?[index].stringValue ?? '0',
            type: type,
            isAgency: type == true
                ? (data?[index].senderEntity?.type == 'agency')
                : (data?[index].receiverEntity?.type == 'agency'),
          );
        },
      ),
    );
  }
}
