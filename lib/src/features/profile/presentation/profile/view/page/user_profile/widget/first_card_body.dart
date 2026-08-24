import 'package:flutter/cupertino.dart';
import 'package:general/src/features/cp/presentation/cp_store/bloc/cp_profile_bloc/cp_profile_bloc.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/moment/moment.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_likes_bloc/get_moment_likes_event.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_likes_bloc/moment_likes_bloc_bloc.dart';
import 'package:general/src/features/moment/presentation/view/widgets/moment_item.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/collected_achievements.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/collected_gifts.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/cp_block_view.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/support_card.dart';
import '../../../../../../../../../reels_viewer/reels_viewer.dart';
import '../../../../../medals/bloc/badge_bloc/badges_bloc.dart';
import '../../../widgets/f_f_f_body.dart';
import '../bloc/get_user_intro_bloc/get_user_intro_bloc.dart';
import '../bloc/get_user_support/get_user_support_bloc.dart';
import '../bloc/gift_history_bloc/gift_history_bloc.dart';
import 'collected_rides.dart';
import 'gifts_tab_bar_body.dart';
part 'tab_view_body.dart';
part 'my_reels_view.dart';

class FirstCardBody extends StatefulWidget {
  const FirstCardBody({
    super.key,
    required this.user,
    this.verticalP,
    this.isProfile,
    this.horizontalP,
    this.isVip,
  });

  final double? verticalP;
  final double? horizontalP;
  final bool? isVip;
  final bool? isProfile;
  final UserEntity? user;

  @override
  State<FirstCardBody> createState() => _FirstCardBodyState();
}

class _FirstCardBodyState extends State<FirstCardBody>
    with TickerProviderStateMixin {
  final _bloc = di<MomentBloc>();

  @override
  void initState() {
    _bloc.add(
        FetchMomentData(type: '1', userId: widget.user?.id.toString() ?? ''));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingSymmetric(
        vertical: widget.verticalP ?? 20.h,
        horizontal: widget.horizontalP ?? 0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          10.hBox,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              UserImage(
                image: widget.user?.profile?.image ?? '',
                imageSize: 55.h,
                frameSize:
                    widget.user?.frame != null && widget.user?.frame != ''
                        ? 70.w
                        : 65.r,
                frame: widget.user?.frame ?? '',
                boxFit: BoxFit.cover,
                borderRadius: 60.radius,
              ),
              10.wBox,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 230.w,
                          minWidth: 1.w,
                        ),
                        child: GradientTextVip(
                            isVip: widget.user?.vip != null &&
                                    widget.user!.vip!.color!.isNotEmpty
                                ? true
                                : false,
                            text: '${widget.user?.name}',
                            color: widget.user?.vip != null &&
                                    widget.user!.vip!.color!.isNotEmpty
                                ? Color((int.parse(widget.user!.vip!.color!
                                    .replaceAll('#', '0xff'))))
                                : ColorManager.black,
                            mainAxisAlignment: MainAxisAlignment.start,
                            textAlign: TextAlign.center,
                            textStyle: context.bodyMedium
                                .size(14)
                                .w600
                                .colorExt(
                                  widget.user?.vip != null &&
                                          widget.user!.vip!.color!.isNotEmpty
                                      ? Color((int.parse(widget
                                          .user!.vip!.color!
                                          .replaceAll('#', '0xff'))))
                                      : ColorManager.blackColor,
                                )),
                      ),
                      10.wBox,
                      Container(
                        padding: context.paddingAll(
                          5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: 20.radius,
                          color: ColorManager.tapBarDivider,
                        ),
                        child: Icon(
                          widget.user?.profile?.gender == 1
                              ? Icons.male
                              : Icons.female,
                          color: ColorManager.lightDarkText,
                          size: 12.r,
                        ),
                      ),
                    ],
                  ),
                  10.hBox,
                  Row(
                    children: [
                      (widget.user?.country?.id ?? '') != ''
                          ? Row(
                              children: [
                                ImageViewWidget(
                                  url: EndPoints.getImage(
                                      '${widget.user?.country?.photo}'),
                                  height: 15,
                                  width: 22,
                                  boxFit: BoxFit.cover,
                                ),
                                5.wBox,
                                TextWidget(
                                  '${widget.user?.country?.nameEn?.replaceRange(3, null, '').toUpperCase()}',
                                  style: context.bodyMedium.w400
                                      .colorExt(
                                        ColorManager.lightDarkText,
                                      )
                                      .copyWith(height: 0.5, fontSize: 11.sp),
                                )
                              ],
                            )
                          : const SizedBox(),
                      10.wBox,
                      IdWithCopyIcon(
                        needCopyIcon: true,
                        isSpecial: (widget.user?.specialId != null &&
                            (widget.user?.specialId ?? '') != ''),
                        specialImg: widget.user?.idImage ?? '',
                        color: widget.user?.imageColorEntity?.color,
                        img: widget.user?.imageColorEntity?.image,
                        idStyle: context.bodyMedium.w400
                            .colorExt(ColorManager.lightDarkText)
                            .copyWith(height: 0.1, fontSize: 11.sp),
                        userId: widget.user?.uuid ?? '',
                      ),
                    ],
                  ),
                  10.hBox,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      if ((widget.user?.level?.senderLevel ?? '') != '') ...[
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: ImageViewWidget(
                            url: widget.user?.level?.senderImage ?? "",
                            width: 50.w,
                            height: 15.h,
                            boxFit: BoxFit.fill,
                            radius: 20,
                          ),
                        )
                      ],
                      if ((widget.user?.level?.reciverLevel ?? '') != '') ...[
                        5.wBox,
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: ImageViewWidget(
                            url: widget.user?.level?.receiverImage ?? "",
                            width: 50.w,
                            height: 15.h,
                            boxFit: BoxFit.fill,
                            radius: 20,
                          ),
                        )
                      ],
                      if (widget.user?.vip != null &&
                          widget.user?.vip?.level != 0) ...[
                        5.wBox,
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: ImageViewWidget(
                            url: widget.user?.vip?.img1 ?? "",
                            width: 50.w,
                            height: 15.h,
                            boxFit: BoxFit.fill,
                            radius: 20,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              if (widget.user?.vip != null && widget.user?.vip?.level != 0) ...[
                const Spacer(),
                ImageViewWidget(
                  url: EndPoints.getImage(widget.user?.vip?.oldImage ?? ""),
                  width: 40.w,
                  height: 45.h,
                  boxFit: BoxFit.cover,
                ),
              ]
            ],
          ),
          15.hBox,
          FFLFBody(
            textColor: ColorManager.lightDarkText,
            isMyProfile: widget.isProfile,
            dividerColor: ColorManager.lightDarkText.withValues(alpha: (0.1)),
            horizontalP: 0.w,
            verticalP: 0,
            data: widget.user,
          ),
          15.hBox,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              10.wBox,
              TextWidget(
                widget.user?.bio != null && widget.user?.bio != ''
                    ? widget.user!.bio!
                    : StringManager.bio.tr(),
                style: context.bodyMedium.w400.copyWith(
                    height: 0.5,
                    color: ColorManager.lightDarkText,
                    fontSize: 12.sp),
              ),
            ],
          ),
          5.hBox,
        ],
      ),
    );
  }
}
