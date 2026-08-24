import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/presentation/create_agency/bloc/agency_bloc/agency_bloc.dart';
import '../../../../../core/widgets/search_container_visibity.dart';
import '../../../../home/presentation/search_screen/bloc/search_manager/search_bloc.dart';
import '../../../../home/presentation/search_screen/bloc/search_manager/search_events.dart';
import '../bloc/create_agency_bloc/create_agency_bloc.dart';
import '../bloc/create_agency_bloc/create_agency_event.dart';
import '../bloc/create_agency_bloc/create_agency_state.dart';

part 'components/card_add_images_body.dart';

part 'components/card_add_video_body.dart';

part 'components/create_agency_body.dart';

part 'components/list_view_of_users_body.dart';

part 'widgets/card_column_text_input_widget.dart';

part 'widgets/card_row_text_input_widget.dart';

part 'widgets/icon_button_widget.dart';

class CreateAgencyScreen extends StatelessWidget {
  const CreateAgencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar:  AppBarWidget(
       title: StringManager.agenciesRequest.tr(),
      ),
      body: SizedBox(
        height: MediaQuery.sizeOf(context).height,
        width: MediaQuery.sizeOf(context).width,
        child: const _CreateAgencyFormBody(),
      ),
    );
  }
}
