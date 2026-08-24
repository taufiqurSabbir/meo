part of 'package:general/src/features/agency/presentation/charge_agency/view/component/details_charge_agency/view/details_charge_agency_screen.dart';

class _CustomRowData extends StatelessWidget {
  const _CustomRowData({
    required this.img,
    required this.type,
    required this.name,
    required this.uuid,
    required this.id,
    required this.value,
    required this.stringValue,
    required this.date,
    required this.isAgency,
    required this.idImage,
    required this.coloredName,
    required this.imageColorEntity,
  });

  final String? img;
  final String? uuid;
  final String? id;
  final String? name;
  final int? value;
  final String? stringValue;
  final String? date;
  final bool? isAgency;
  final String? idImage;
  final String? coloredName;
  final ImageColorEntity? imageColorEntity;
  final bool type;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isAgency ?? false) {
          di<GetChargeAgencyBloc>().add(
            GetChargeAgencyEvent(
                agencyId: int.parse(id ?? '0'), isFirstLoading: true),
          );
          Navigator.push(context, MaterialPageRoute(
            builder: (context) {
              return ShowShippingAgency(
                agencyData: null,
                isProfile: true,
                id: int.parse(id ?? '0'),
              );
            },
          ));
        } else {
          Methods()
              .userProfileNavigator(context: context, userId: id.toString());
        }
      },
      child: Container(
        padding: context.paddingSymmetric(horizontal: 15, vertical: 5),
        margin: context.paddingSymmetric(vertical: 5, horizontal: 7),
        decoration: BoxDecoration(
          color: ColorManager.white,
          borderRadius: 15.radius,
          border: Border.all(
            color: ColorManager.transparent,
          ),
        ),
        width: ScreenUtil().screenWidth,
        child: Row(
          children: [
            Row(
              children: [
                SizedBox(
                  height: 55.h,
                  width: 55.w,
                  child: ImageViewWidget(
                    url: EndPoints.getImage(img ?? ''),
                    height: 55.h,
                    width: 55.w,
                    radius: isAgency == true ? 0 : 60,
                  ),
                ),
                10.wBox,
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GradientTextVip(
                      isVip: isAgency == false ? coloredName != "" : false,
                      width: ScreenUtil().screenWidth * 0.5,
                      text: name ?? "",
                      color: isAgency == false
                          ? coloredName != ""
                              ? Color((int.parse(
                                  coloredName!.replaceAll('#', '0xff'))))
                              : ColorManager.black
                          : ColorManager.black,
                      mainAxisAlignment: MainAxisAlignment.center,
                      textAlign: TextAlign.center,
                      textStyle: context.bodyMedium.size(14).w600.colorExt(
                            isAgency == false
                                ? coloredName != ""
                                    ? Color((int.parse(
                                        coloredName!.replaceAll('#', '0xff'))))
                                    : ColorManager.blackColor
                                : ColorManager.blackColor,
                          ),
                    ),
                    7.hBox,
                    IdWithCopyIcon(
                      userId: uuid ?? "",
                      idStyle: context.bodyMedium.size(12).colorExt(
                          ColorManager.blackColor.withValues(alpha: 0.5)),
                      idColor: ColorManager.blackColor.withValues(alpha: 0.5),
                      needCopyIcon: true,
                      isSpecial:
                          isAgency == false ? ((idImage ?? '') != '') : false,
                      specialImg: isAgency == false ? idImage ?? '' : '',
                      color: isAgency == false ? imageColorEntity?.color : null,
                      img: isAgency == false ? imageColorEntity?.image : null,
                      mainAxisAlignment: MainAxisAlignment.start,
                    ),
                    TextWidget(
                      Methods.formatTime(date ?? ""),
                      style: context.bodyMedium.size(12).colorExt(
                          ColorManager.blackColor.withValues(alpha: 0.5)),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Container(
              height: 20.h,
              width: 50.w,
              decoration: BoxDecoration(
                color: type
                    ? (Colors.green.withValues(alpha: 0.2))
                    : (Colors.red.withValues(alpha: 0.2)),
                borderRadius: 3.radius,
              ),
              child: Center(
                child: FittedBox(
                  child: TextWidget(
                    Methods().convertToAbbreviatedString(value ?? 0).toString(),
                    style: context.bodyMedium.size(16).bold.colorExt(
                          type ? Colors.green : Colors.red,
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
