part of 'package:general/src/features/profile/presentation/profile/view/profile_screen.dart';

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.data});

  final MyDataEntity data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: context.paddingSymmetric(horizontal: 14.0),
          child: Padding(
            padding: context.paddingOnly(start: data.frame == "" ? 10 : 5),
            child: UserInfoRow(
              user_: MyDataModel.getInstance()
                  .convertMyDataEntityToUserEntity(data),
            ),
          ),
        ),
        20.hBox,
        Container(
          decoration: const BoxDecoration(
            color: ColorManager.white,
            boxShadow: [
              BoxShadow(
                color: ColorManager.white,
                blurRadius: 20,
                spreadRadius: 2,
                offset: Offset(0, -20),
              ),
            ],
          ),
          child: Padding(
            padding:
                context.paddingOnly(start: 15.0, end: 15, top: 5, bottom: 20),
            child: FFLFBody(
              isMyProfile: true,
              horizontalP: 0.w,
              data: MyDataModel.getInstance()
                  .convertMyDataEntityToUserEntity(data),
            ),
          ),
        ),
        Container(
          height: 10.h,
          width: ScreenUtil().screenWidth,
          color: const Color(0xffF5F5F5),
        ),
        const SecondCard(),
        Container(
          height: 10.h,
          width: ScreenUtil().screenWidth,
          color: const Color(0xffF5F5F5),
        ),
        const ThirdCardBody(),
        10.hBox,
      ],
    );
  }
}
