import 'dart:async';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_events.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_states.dart';
import 'package:general/src/features/room/room.dart';

import '../../../../../core/index.dart';

class KickoutBloc extends Bloc<KickOutEvents,KickoutStates>{
  final KickOutUC kickoutUC ;

  KickoutBloc({required this.kickoutUC}):super(InitialKickoutState()){
    on<KickOutUser>(kickout);
  }

  FutureOr<void> kickout(KickOutUser event, Emitter<KickoutStates> emit) async{
     emit(LoadingKickoutState());

     final result = await kickoutUC.call(KickOutParameter(ownerId: event.ownerId, userId: event.userId, minutes:event.minutes, roomId: event.roomId));

     result.fold(
           (l) => emit(ErrorKickoutState(errorMessage: NetworkExceptions.getErrorMessage(l))),
           (r) => emit(SuccessKickoutState(successMessage: r)),
     );

  }
}