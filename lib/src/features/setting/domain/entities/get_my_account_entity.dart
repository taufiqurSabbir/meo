import 'package:equatable/equatable.dart';

class MyAccountsEntity extends Equatable {
  final CurrentEntity? current;
  final List<OtherEntity>? other;

  const MyAccountsEntity({
    this.current,
    this.other,
  });

  @override
  List<Object?> get props => [current, other];
}

class CurrentEntity extends Equatable {
  final String image;
  final String name;
  final String uuid;
  final int userType;
  final int senderLevel;
  final int receivedLevel;
  final int unreadMessages;
  final String key;
  final String expire;
  final String frame;
  final String frameId;
  final bool canSwitch;
  final VipEntity vip;
  final String specialColor;
  final int specialId;
  final String specialIdImage;
  final CountryEntity country;
  final ImageColorEntity imageColor;
  final LevelEntity level;
  final List<int> userTypes;

  const CurrentEntity({
    required this.image,
    required this.name,
    required this.uuid,
    required this.userType,
    required this.senderLevel,
    required this.receivedLevel,
    required this.unreadMessages,
    required this.key,
    required this.expire,
    required this.canSwitch,
    required this.vip,
    required this.specialColor,
    required this.specialId,
    required this.specialIdImage,
    required this.imageColor,
    required this.country,
    required this.level,
    required this.userTypes,
    required this.frame,
    required this.frameId,
  });

  @override
  List<Object?> get props =>
      [
        image,
        name,
        uuid,
        userType,
        senderLevel,
        receivedLevel,
        unreadMessages,
        key,
        expire,
        canSwitch,
        vip,
        specialColor,
        specialId,
        specialIdImage,
        imageColor,
        country,
        level,
        userTypes,
        frame,
        frameId,
      ];
}

class OtherEntity extends Equatable {
  final int id;
  final String image;
  final String name;
  final String uuid;
  final int userType;
  final int senderLevel;
  final int receivedLevel;
  final int unreadMessages;
  final String key;
  final String expire;
  final bool canSwitch;
  final VipEntity vip;
  final String specialColor;
  final int specialId;
  final String specialIdImage;
  final CountryEntity country;
  final ImageColorEntity imageColor;
  final LevelEntity level;
  final List<int> userTypes;
  final String frame;
  final String frameId;


  const OtherEntity({
    required this.id,
    required this.image,
    required this.name,
    required this.uuid,
    required this.userType,
    required this.senderLevel,
    required this.receivedLevel,
    required this.unreadMessages,
    required this.key,
    required this.expire,
    required this.canSwitch,
    required this.vip,
    required this.specialColor,
    required this.specialId,
    required this.specialIdImage,
    required this.imageColor,
    required this.country,
    required this.level,
    required this.userTypes,
    required this.frame,
    required this.frameId,
  });

  @override
  List<Object> get props =>
      [
        id,
        image,
        name,
        uuid,
        userType,
        senderLevel,
        receivedLevel,
        unreadMessages,
        key,
        expire,
        canSwitch,
        vip,
        specialColor,
        specialId,
        specialIdImage,
        level,
        imageColor,
        country,
        userTypes,
        frame,
        frameId,
      ];
}

class CountryEntity extends Equatable {
  final int id;
  final String name;
  final String flag;
  final String language;
  final String eName;
  final String phoneCode;
  final String iso;

  const CountryEntity({
    required this.id,
    required this.name,
    required this.flag,
    required this.language,
    required this.eName,
    required this.phoneCode,
    required this.iso,
  });

  @override
  List<Object> get props => [id, name, flag, language, eName, phoneCode, iso];
}

class VipEntity extends Equatable {
  final int id;
  final int level;
  final String name;
  final int price;
  final String imgOld;
  final String img;
  final String image;
  final String imageFromWares;
  final int expire;
  final int wareId;
  final String color;
  final bool vipGifts;
  final bool vipUploadGif;
  final String coloredName;

  const VipEntity({
    required this.id,
    required this.level,
    required this.name,
    required this.price,
    required this.imgOld,
    required this.img,
    required this.image,
    required this.imageFromWares,
    required this.expire,
    required this.wareId,
    required this.color,
    required this.vipGifts,
    required this.vipUploadGif,
    required this.coloredName,
  });

  @override
  List<Object?> get props =>
      [
        id,
        level,
        name,
        price,
        imgOld,
        img,
        image,
        imageFromWares,
        expire,
        wareId,
        color,
        vipGifts,
        vipUploadGif,
        coloredName
      ];
}

class LevelEntity extends Equatable {
  final String receiverImg;
  final String senderImg;

  const LevelEntity({
    required this.receiverImg,
    required this.senderImg,
  });

  @override
  List<Object> get props => [receiverImg, senderImg];
}

class ImageColorEntity extends Equatable {
  final int id;
  final String name;
  final String image;
  final String color;
  final String createdAt;
  final String updatedAt;

  const ImageColorEntity({
    required this.id,
    required this.name,
    required this.image,
    required this.color,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object> get props => [id, name, image, color, createdAt, updatedAt];
}
