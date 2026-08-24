part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class RowVip extends StatelessWidget {
  const RowVip({
    super.key,
    required this.user,
  });

  final UserEntity? user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingOnly(top: 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: user?.frame == null|| user!.frame == ''  ?Border.all(
                    width: 3.w,
                    color: ColorManager.primary,
                  ): null,
                ),
                child: UserImage(
                  image: user?.profile?.image ?? '',
                  imageSize: 70.w,
                  frameSize:  user?.frame != null&& user!.frame != ''  ? 90.w : null,
                  frame: user?.frame ?? '',
                  boxFit: BoxFit.cover,
                  borderRadius: 50.radius,
                ),
              ),
              TextWidget(
                textAlign: TextAlign.right,
                user?.name ?? '',
                style: context.bodyLarge.w600.copyWith(fontSize: 16.sp),
              ),
            ],
          ),
          const Spacer(),
          (user?.vip?.level ?? 0) != 0
              ? ShowSVGA(
                  svgaAssetPath: AssetsManager.vip1(vip: (user?.vip?.level ?? 0)),
                  width: 100.w,
                  height: 100.h,
                )
              : const SizedBox(),
        ],
      ),
    );
  }
}
