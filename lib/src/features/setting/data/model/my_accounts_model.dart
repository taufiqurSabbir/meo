import 'package:general/src/core/index.dart';
import 'package:general/src/features/setting/domain/entities/get_my_account_entity.dart';

class MyAccountsModel extends MyAccountsEntity {
  const MyAccountsModel({
    CurrentModel? current,
    List<OtherModel>? other,
  }) : super(current: current, other: other);

  factory MyAccountsModel.fromJson(Map<String, dynamic> json) {
    return MyAccountsModel(
      current: json['current'] != null
          ? CurrentModel.fromJson(json['current'])
          : null,
      other: json['other'] != null
          ? (json['other'] as List).map((e) => OtherModel.fromJson(e)).toList()
          : null,
    );
  }
}

class CurrentModel extends CurrentEntity {
  const CurrentModel({
    required super.image,
    required super.name,
    required super.uuid,
    required super.userType,
    required super.senderLevel,
    required super.receivedLevel,
    required super.unreadMessages,
    required super.key,
    required super.expire,
    required super.canSwitch,
    required super.vip,
    required super.specialColor,
    required super.specialId,
    required super.specialIdImage,
     required super.imageColor,
    required super.country,
    required super.level,
    required super.userTypes,
    required super.frame,
    required super.frameId,
  });

  factory CurrentModel.fromJson(Map<String, dynamic> json) {
    return CurrentModel(
      image: parseValue<String>(json['image'], ''),
      name: parseValue<String>(json['name'], ''),
      uuid: parseValue<String>(json['uuid'], ''),
      userType: parseValue<int>(json['user_type'], 0),
      senderLevel: parseValue<int>(json['sender_level'], 0),
      receivedLevel: parseValue<int>(json['received_level'], 0),
      unreadMessages: parseValue<int>(json['unread_messages'], 0),
      key: parseValue<String>(json['key'], ''),
      expire: parseValue<String>(json['expire'], ''),
      canSwitch: parseValue<bool>(json['can_switch'], false),
      vip: VipModel.fromJson(json['vip'] ?? {}),
      specialColor: parseValue<String>(json['special_color'], ''),
      specialId: parseValue<int>(json['special_id'], 0),
      specialIdImage: parseValue<String>(json['special_id_image'], ''),
      imageColor: ImageColorModel.fromJson(json['image_color'] ?? {}),
      country: CountryModel.fromJson(json['country'] ?? {}),
      level: LevelModel.fromJson(json['level'] ?? {}),
      userTypes: (json['user_types'] as List<dynamic>?)
              ?.map((element) => int.tryParse(element.toString()) ?? 0)
              .toList() ??
          [],
      frame: parseValue<String>(json['frame'], ''),
      frameId: parseValue<String>(json['frame_id'], ''),
    );
  }
}

class OtherModel extends OtherEntity {
  const OtherModel({
    required super.id,
    required super.image,
    required super.name,
    required super.uuid,
    required super.userType,
    required super.senderLevel,
    required super.receivedLevel,
    required super.unreadMessages,
    required super.key,
    required super.expire,
    required super.canSwitch,
    required super.vip,
    required super.specialColor,
    required super.specialId,
    required super.specialIdImage,
    required super.imageColor,
    required super.country,
    required super.level,
    required super.userTypes,
    required super.frame,
    required super.frameId,
  });

  factory OtherModel.fromJson(Map<String, dynamic> json) {
    return OtherModel(
      id: parseValue<int>(json['id'], 0),
      image: parseValue<String>(json['image'], ''),
      name: parseValue<String>(json['name'], ''),
      uuid: parseValue<String>(json['uuid'], ''),
      userType: parseValue<int>(json['user_type'], 0),
      senderLevel: parseValue<int>(json['sender_level'], 0),
      receivedLevel: parseValue<int>(json['received_level'], 0),
      unreadMessages: parseValue<int>(json['unread_messages'], 0),
      key: parseValue<String>(json['key'], ''),
      expire: parseValue<String>(json['expire'], ''),
      canSwitch: parseValue<bool>(json['can_switch'], false),
      vip: VipModel.fromJson(json['vip'] ?? {}),
      specialColor: parseValue<String>(json['special_color'], ''),
      specialId: parseValue<int>(json['special_id'], 0),
      specialIdImage: parseValue<String>(json['special_id_image'], ''),
      imageColor: ImageColorModel.fromJson(json['image_color'] ?? {}),
      country: CountryModel.fromJson(json['country'] ?? {}),
      level: LevelModel.fromJson(json['level'] ?? {}),
      userTypes: (json['user_types'] as List<dynamic>?)
              ?.map((e) => int.tryParse(e.toString()) ?? 0)
              .toList() ??
          [],
      frame: parseValue<String>(json['frame'], ''),
      frameId: parseValue<String>(json['frame_id'], ''),

    );
  }
}

class CountryModel extends CountryEntity {
  const CountryModel({
    required super.id,
    required super.name,
    required super.flag,
    required super.language,
    required super.eName,
    required super.phoneCode,
    required super.iso,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    return CountryModel(
      id: parseValue<int>(json['id'], 0),
      name: parseValue<String>(json['name'], ''),
      flag: parseValue<String>(json['flag'], ''),
      language: parseValue<String>(json['language'], ''),
      eName: parseValue<String>(json['e_name'], ''),
      phoneCode: parseValue<String>(json['phone_code'], ''),
      iso: parseValue<String>(json['iso'], ''),
    );
  }
}

class VipModel extends VipEntity {
  const VipModel({
    required super.id,
    required super.level,
    required super.name,
    required super.price,
    required super.imgOld,
    required super.img,
    required super.image,
    required super.imageFromWares,
    required super.expire,
    required super.wareId,
    required super.color,
    required super.vipGifts,
    required super.vipUploadGif,
    required super.coloredName,
  });

  factory VipModel.fromJson(Map<String, dynamic> json) {
    return VipModel(
      id: parseValue<int>(json['id'], 0),
      level: parseValue<int>(json['level'], 0),
      name: parseValue<String>(json['name'], ''),
      price: parseValue<int>(json['price'], 0),
      imgOld: parseValue<String>(json['img_old'], ''),
      img: parseValue<String>(json['img'], ''),
      image: parseValue<String>(json['image'], ''),
      imageFromWares: parseValue<String>(json['image_from_wares'], ''),
      expire: parseValue<int>(json['expire'], 0),
      wareId: parseValue<int>(json['ware_id'], 0),
      color: parseValue<String>(json['color'], ''),
      vipGifts: parseValue<bool>(json['vip_gifts'], false),
      vipUploadGif: parseValue<bool>(json['vip_upload_gif'], false),
      coloredName: parseValue<String>(json['colored_name'], ''),
    );
  }
}

class LevelModel extends LevelEntity {
  const LevelModel({
    required super.receiverImg,
    required super.senderImg,
  });

  factory LevelModel.fromJson(Map<String, dynamic> json) {
    return LevelModel(
      receiverImg: parseValue<String>(json['receiver_img'], ''),
      senderImg: parseValue<String>(json['sender_img'], ''),
    );
  }
}


class ImageColorModel extends ImageColorEntity {
  const ImageColorModel({
    required super.id,
    required super.name,
    required super.image,
    required super.color,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ImageColorModel.fromJson(Map<String, dynamic> json) {
    return ImageColorModel(
      id: parseValue<int>(json['id'], 0),
      name: parseValue<String>(json['name'], ''),
      image: parseValue<String>(json['image'], ''),
      color: parseValue<String>(json['color'], ''),
      createdAt: parseValue<String>(json['created_at'], ''),
      updatedAt: parseValue<String>(json['updated_at'], ''),
    );
  }
}
