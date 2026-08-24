import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class BaseCreateAgencyEvent extends Equatable {
  const BaseCreateAgencyEvent();
}

class CreateAgencyEvent extends BaseCreateAgencyEvent {
  final File? frontIdCard, backIdCard, video;
  final String phone, email, country, apps, username;
  final int salary, userId, count;
  const CreateAgencyEvent({
    required this.frontIdCard,
    required this.backIdCard,
    required this.video,
    required this.phone,
    this.email = "",
    required this.country,
    required this.userId,
    required this.apps,
    required this.count,
    required this.username,
    required this.salary,
  });

  @override
  List<Object?> get props => [
        frontIdCard,
        backIdCard,
        video,
        phone,
        email,
        country,
        userId,
        apps,
        count,
        username,
        salary,
      ];
}
