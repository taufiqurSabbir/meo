

import 'package:general/src/features/auth/data/model/user_model.dart';

class BlockListModel {
  final List<UserModel> data;
  const BlockListModel({required this.data});
  factory BlockListModel.fromJson(Map<String, dynamic> json) {
    return BlockListModel(
      data: List<UserModel>.from(
          json['data'].map((x) => UserModel.fromJson(x))),
    );
  }
}
