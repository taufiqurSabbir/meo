part of 'package:general/src/features/agency/presentation/search_agency_screen/view/search_for_agency_screen.dart';

class SearchItemWidget extends StatelessWidget {
  final String id;
  final String ownerId;
  final String name;
  final String bio;
  final String image;
  final String usersNumber;
  final bool isSelected;
  final String ownerImage;
  final VoidCallback onTap;
  final bool? isMaster;

  const SearchItemWidget({
    super.key,
    this.isSelected = false,
    this.isMaster = false,
    required this.id,
    required this.name,
    required this.image,
    required this.ownerImage,
    required this.ownerId,
    required this.usersNumber,
    required this.onTap,
    required this.bio,

  });

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: context.paddingSymmetric(horizontal: 10, vertical: 10),
        margin: context.paddingSymmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          color: ColorManager.white,
          borderRadius: 15.radius,
          border: Border.all(
            color: isSelected ? ColorManager.primary : ColorManager.transparent,
          ),
        ),
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                UserImage(
                  image: image,
                  imageSize: 55.w,
                  borderRadius: 50.radius,

                ),
                10.wBox,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: ScreenUtil().screenWidth * 0.45,
                      child:
                      TextWidget(
                        name,
                        style: context.bodyMedium.w600
                            .size(14)
                            .colorExt(ColorManager.black),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    3.hBox,
                    IdWithCopyIcon(
                      userId: id,
                      needCopyIcon: true,
                      idColor: ColorManager.black.withValues(alpha: (0.5 )),
                      idStyle: context.bodyMedium.size(11).w500.colorExt( Colors.black.withValues(alpha: (0.5 ))),
                    ),
                    3.hBox,
                    SizedBox(
                      width: ScreenUtil().screenWidth * 0.45,
                      child: TextWidget(
                        bio,
                        style: context.bodyMedium.w500
                            .size(11)
                            .colorExt(ColorManager.black.withValues(alpha: (0.5 ))),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    // Row(
                    //   children: [
                    //     Image.asset(
                    //       AssetsManager.persons,
                    //       scale: 2.5,
                    //       color: ColorManager.grey,
                    //     ),
                    //     Text(
                    //       usersNumber.toString(),
                    //       style: context.bodyMedium
                    //           .colorExt(ColorManager.greyTextColor),
                    //     ),
                    //   ],
                    // ),
                  ],
                ),
                const Spacer(),

                // ButtonWidget(
                //   onPressed: () {
                //     di<JoinToAgenciesBloc>().add(
                //       JoinToAgencyEvent(agencyId: id, context: context),
                //     );
                //   },
                //   title: StringManager.joinAgency,
                //   isFittedBox: false,
                //   fontSize: 12,
                //   backgroundColors: ColorManager.joinPurpelColors,
                //   radius: 4,
                //   height: 30.h,
                //   width: 80.w,
                // )
                // (isMaster == true)
                //     ?
                InkWell(

                  onTap: () {

                    Methods().userProfileNavigator(
                      context: context,
                      //isPushAndRemoveUntil: true,
                      userId: ownerId,
                    );


                  },
                  child:   Icon(
                    Icons.navigate_next_sharp,
                    size: 20.5.h,
                    color: ColorManager.black.withValues(alpha: (0.5 )),
                  ),
                  // child: UserImage(
                  //   image: EndPoints.getImage(ownerImage),
                  //   imageSize: 40.w,
                  // ),
                )
                // : const SizedBox(),
              ],
            ),
            ),
        );
    }
}
