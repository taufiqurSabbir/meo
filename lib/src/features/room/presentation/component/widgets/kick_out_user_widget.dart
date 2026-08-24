import '../../../../../core/index.dart';

class KickOutUserWidget extends StatelessWidget {
  final bool isKick;
  final Map<String, dynamic> durationKickout;

  const KickOutUserWidget({
    required this.durationKickout,
    required this.isKick,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isKick ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: Container(
        height: 50.h,
        width: 200.w,
        padding: EdgeInsets.symmetric(
          horizontal: 10.w,
          vertical: 5.h,
        ),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            StringManager
                .bloc(
                  durationKickout:
                      durationKickout['durationKickout'].toString(),
                )
                .tr(),
            style: const TextStyle(color: ColorManager.white,),
          ),
        ),
      ),
    );
  }
}
