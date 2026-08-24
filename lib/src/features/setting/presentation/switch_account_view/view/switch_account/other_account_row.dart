import 'package:general/src/features/setting/domain/entities/get_my_account_entity.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_event.dart';

import '../../../../../../core/index.dart';

class OtherAccountRow extends StatelessWidget {
  final OtherEntity? otherModel;

  const OtherAccountRow({super.key, required this.otherModel});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(10.h),
        child: InkWell(
          onDoubleTap: () {},
          onTap: () {
            if (LayoutPage.isKeepInRoom.value == true) {
              Methods.showToast(context,
                  message: StringManager.exitRoomFirst, isError: true);
            } else {
              di<SwitchAccountBloc>().add(
                SwitchAccountEvent(
                  SwitchAccountParam(
                    id: otherModel?.id.toString() ?? "",
                    key: otherModel?.key ?? "",
                    name: otherModel?.name ?? "",
                  ),
                ),
              );
            }
          },
          child: Row(
            children: [
              UserImage(
                image: EndPoints.getImage(
                  otherModel?.image ?? "",
                ),
                imageSize: 60.h,
              ),
              10.wBox,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  10.wBox,
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 10.w,
                      maxWidth: 150.w,
                    ),
                    child: Text(
                      otherModel?.name ?? " ",
                    ),
                  ),
                  15.wBox,
                  Text(
                    'ID: ${otherModel?.uuid}',
                  ),
                ],
              ),
            ],
          ),
        ));
  }
}
