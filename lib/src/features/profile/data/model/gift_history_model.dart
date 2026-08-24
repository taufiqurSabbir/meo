import '../../../../core/utils/methods.dart';

class GiftHistoryModel {
  final String num;

  final GiftHistoryItemModel data;

  GiftHistoryModel({required this.num, required this.data});

  factory GiftHistoryModel.fromJson(Map<String, dynamic> json) {
    return GiftHistoryModel(
        num: parseValue<String>(json['num'], ''),
        data: GiftHistoryItemModel.fromJson(json['gift']));
  }
}

class GiftHistoryItemModel {
  final String img;
  final String name;
  GiftHistoryItemModel({required this.img, required this.name});

  factory GiftHistoryItemModel.fromJson(Map<String, dynamic> json) {
    return GiftHistoryItemModel(
      img: parseValue<String>(json['img'], ''),
      name: parseValue<String>(json['name'], ''),
    );
  }
}
