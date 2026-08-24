part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _NormalAppBarBody extends StatelessWidget {
  final MessagesParameter params;
  const _NormalAppBarBody({required this.params});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            size: 18.5.h,
            color: ColorManager.black,
          ),
        ),
        10.wBox,
        GestureDetector(
          onTap: () {
            Methods().userProfileNavigator(
              context: context,
              userId: params.userId,
            );
          },
          child: ImageViewWidget(
            url: params.image,
            height: 45,
            width: 45,
            radius: 25,
          ),
        ),
        10.wBox,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget(
                params.name,
                style: context.bodyMedium.w600,
              ),
              5.hBox,
              BlocBuilder<UserOnlineBloc, UserOnlineState>(
                bloc: di<UserOnlineBloc>(),
                builder: (context, state) {
                  return Row(
                    children: [
                      // Container(
                      //   height: 10,
                      //   width: 10,
                      //   decoration: BoxDecoration(
                      //     shape: BoxShape.circle,
                      //     color: state.online == 0
                      //         ? Colors.grey
                      //         : Colors.green.shade800,
                      //   ),
                      // ),
                      // 5.wBox,
                      TextWidget(
                        /* state.reqState.isLoading
                            ? "Updatting ..."
                            : */
                        state.online == 0
                            ? StringManager.offline.tr()
                            : StringManager.online.tr(),
                        style: context.bodySmall.colorExt(
                          /* state.reqState.isLoading || */ state.online == 0
                              ? ColorManager.greyTextColor
                              : Colors.green.shade800,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
