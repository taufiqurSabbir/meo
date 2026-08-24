
import 'package:equatable/equatable.dart';

abstract class KickOutEvents extends Equatable {}

class KickOutUser extends KickOutEvents{
  final String ownerId ;
  final String roomId ;
  final String userId ;
  final String minutes ;

  KickOutUser({required this.ownerId,required this.userId, required this.minutes, required this.roomId});

  @override
  List<Object?> get props => [ownerId,userId,minutes, roomId];

}