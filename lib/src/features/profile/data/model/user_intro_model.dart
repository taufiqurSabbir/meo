import '../../../../core/utils/methods.dart';

class UserIntroModel {
  final String image;
  final int id;

  UserIntroModel({
    required this.image,
    required this.id,
  });

  factory UserIntroModel.fromJson(Map<String, dynamic> json) {
    return UserIntroModel(
      image: parseValue<String>(json['image'], ''),
      id: parseValue<int>(json['id'], 0),
    );
  }
}
