// import 'package:general/src/core/index.dart';
// import 'package:general/src/features/auth/domain/entities/country_entity.dart';
// import 'package:general/src/features/auth/presentation/country/bloc/countries_bloc.dart';
// import 'package:general/src/features/explore/presentation/explore/view/widgets/country_widget.dart';
// import 'package:general/src/features/home/presentation/home/bloc/home_manager/home_bloc.dart';
//
// class CountriesBody extends StatefulWidget {
//   final bool? isPopular;
//   final bool? isFollow;
//   final bool? isGlobal;
//
//   const CountriesBody({
//     super.key,
//     this.isPopular = false,
//     this.isFollow = false,
//     this.isGlobal = false,
//   });
//
//   @override
//   State<CountriesBody> createState() => _CountriesBodyState();
// }
//
// class _CountriesBodyState extends State<CountriesBody> {
//   final bloc = di<CountriesBloc>();
//   late bool isRecommended;
//
//   @override
//   initState() {
//     if (widget.isPopular == true) {
//      // di<HomeBloc>().add(const FetchRelatedRoomsEvent(relatedLoading: false));
//       isRecommended = (bloc.state.countryEntityHot != null) ? false : true;
//     } else if (widget.isFollow == true) {
//       di<HomeBloc>().add(const FetchNearbyRoomsEvent());
//       isRecommended =
//           (bloc.state.countryEntityNearby != null) ? false : true;
//     } else {
//       di<HomeBloc>().add(const FetchHotRoomsEvent(hotLoading: false));
//       isRecommended = (bloc.state.countryEntityRelated != null) ? false : true;
//     }
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<CountriesBloc, CountriesState>(
//       bloc: bloc,
//       builder: (context, state) {
//         return Padding(
//           padding: context.paddingSymmetric(horizontal: 8),
//           child: HandlingDataWidget(
//             reqState: state.requestState,
//             title: StringManager.noCountries.tr(),
//             subTitle: StringManager.noCountriesMsg.tr(),
//             onTap: () => bloc.add(const FetchCountriesEvent()),
//             child: SizedBox(
//               height: 35,
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 scrollDirection: Axis.horizontal,
//                 itemCount:
//                     (state.countries == null ? 0 : state.countries!.length) + 1,
//                 itemBuilder: (context, index) {
//                   if (index == 0) {
//                     return InkWell(
//                       onTap: () {
//                         setState(() {
//                           isRecommended = true;
//                         });
//                         if (widget.isPopular == true) {
//                           // di<HomeBloc>().add(const FetchRelatedRoomsEvent(
//                           //     relatedLoading: false));
//                         } else if (widget.isGlobal == true) {
//                           di<HomeBloc>().add(const FetchHotRoomsEvent(
//                               hotLoading: false));
//                         } else if (widget.isFollow == true) {
//                           di<HomeBloc>().add(const FetchNearbyRoomsEvent(
//                               nearbyLoading: false));
//                         }
//                       },
//                       borderRadius: 30.radius,
//                       child: Container(
//                         padding: context.paddingSymmetric(horizontal: 5),
//                         margin: context.paddingOnly(end: 5),
//                         decoration: BoxDecoration(
//                           color: isRecommended
//                               ? ColorManager.purple100
//                               : ColorManager.purple90.withOpacity(0.6),
//                           borderRadius: 6.radius,
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: [
//                             Image.asset(
//                               AssetsManager.hotRecommended,
//                               height: 20.h,
//                               width: 30.w,
//                             ),
//                             FittedBox(
//                               child: TextWidget(
//                                 StringManager.recommended,
//                                 overflow: TextOverflow.ellipsis,
//                                 style:
//                                     context.bodyMedium.size(12).w400.colorExt(
//                                           Colors.white,
//                                         ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   } else {
//                     int countryIndex = index - 1;
//                     return Padding(
//                       padding: context.paddingSymmetric(horizontal: 5),
//                       child: SizedBox(
//                         child: CountryWidget(
//                           // isFromExplore: widget.isPopular ?? false,
//                           countryEntity: state.countries![countryIndex],
//                           onTap: () {
//                             setState(() {
//                               isRecommended = false;
//                             });
//                             if (widget.isPopular == true) {
//                               // di<HomeBloc>().add(
//                               //   FetchRelatedRoomsEvent(
//                               //     relatedLoading: false,
//                               //     relatedCountryId:
//                               //         state.countries?[countryIndex].id ?? 0,
//                               //   ),
//                               // );
//                               bloc.add(
//                                 SelectedCountryPopularEvent(
//                                   countryEntityHot:
//                                       state.countries?[countryIndex] ??
//                                           const CountryEntity(),
//                                 ),
//                               );
//                             } else if (widget.isFollow == true) {
//                               di<HomeBloc>().add(FetchNearbyRoomsEvent(
//                                   nearbyLoading: false,
//                                   nearbyCountryId:
//                                       state.countries?[countryIndex].id ?? 0));
//
//                               bloc.add(
//                                 SelectedCountryFollowingEvent(
//                                   countryEntityNearby:
//                                       state.countries?[countryIndex] ??
//                                           const CountryEntity(),
//                                 ),
//                               );
//                             } else {
//                               di<HomeBloc>().add(
//                                 FetchHotRoomsEvent(
//                                   hotLoading: false,
//                                   hotCountryId:
//                                       state.countries?[countryIndex].id ?? 0,
//                                 ),
//                               );
//                               bloc.add(
//                                 SelectedCountryGlobalEvent(
//                                   countryEntityRelated:
//                                       state.countries?[countryIndex] ??
//                                           const CountryEntity(),
//                                 ),
//                               );
//                             }
//                           },
//                           isSelected: ((widget.isPopular == true)
//                                       ? state.countryEntityHot?.id
//                                       :(widget.isGlobal == true)? state.countryEntityRelated?.id:state.countryEntityNearby?.id) ==
//                                   state.countries![countryIndex].id &&
//                               isRecommended==false,
//                         ),
//                       ),
//                     );
//                   }
//                 },
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
