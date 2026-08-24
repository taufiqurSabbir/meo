import 'dart:convert';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';

class UserInRoomModel extends Equatable {
  final String? name;
  final int? id;
  final int? wabbleId;
  final String? image;
  final String? frame;
  final int? vipLevel;
  final String? vipImage;
  final String? vipColor;
  final String? vipColorName;
  final String? senderLevelImage;
  final String? receiverLevelImage;
  final String? bio;
  final String? profileFrameId;
  final String? uuid;
  final int? gender;
  final int? age;
  final String? countryImage;
  final String? countryName;
  final String? bubble;
  final int? bubbleId;
  final int? numberOfFriends;
  final int? profileVisitors;
  final int? numberOfFollowings;
  final List<String>? achievementImages;
  final List<int>? userTypes;
  final String? coloredName;
  final num? specialId;
  final String? idImage;
  final bool? isCountryHidden;
  final ImageColorEntity? imageColorEntity;

  const UserInRoomModel({
    this.name,
    this.id,
    this.wabbleId,
    this.image,
    this.frame,
    this.vipLevel,
    this.vipImage,
    this.vipColor,
    this.vipColorName,
    this.senderLevelImage,
    this.receiverLevelImage,
    this.bio,
    this.profileFrameId,
    this.uuid,
    this.gender,
    this.age,
    this.countryImage,
    this.countryName,
    this.bubble,
    this.bubbleId,
    this.numberOfFriends,
    this.profileVisitors,
    this.numberOfFollowings,
    this.achievementImages,
    this.coloredName,
    this.userTypes,
    this.specialId,
    this.idImage,
    this.isCountryHidden,
    this.imageColorEntity,
  });

  UserInRoomModel copyWith({
    String? name,
    int? id,
    int? wabbleId,
    String? image,
    String? frame,
    int? vipLevel,
    String? vipImage,
    String? vipColor,
    String? vipColorName,
    String? senderLevelImage,
    String? receiverLevelImage,
    String? bio,
    String? profileFrameId,
    String? uuid,
    int? gender,
    int? age,
    String? countryImage,
    String? countryName,
    String? bubble,
    int? bubbleId,
    int? numberOfFriends,
    int? profileVisitors,
    int? numberOfFollowings,
    List<String>? achievementImages,
    List<int>? userTypes,
    String? coloredName,
    num? specialId,
    String? idImage,
    bool? isCountryHidden,
    ImageColorEntity? imageColorEntity,
  }) {
    return UserInRoomModel(
      name: name ?? this.name,
      id: id ?? this.id,
      wabbleId: wabbleId ?? this.wabbleId,
      image: image ?? this.image,
      frame: frame ?? this.frame,
      vipLevel: vipLevel ?? this.vipLevel,
      vipImage: vipImage ?? this.vipImage,
      vipColor: vipColor ?? this.vipColor,
      vipColorName: vipColorName ?? this.vipColorName,
      senderLevelImage: senderLevelImage ?? this.senderLevelImage,
      receiverLevelImage: receiverLevelImage ?? this.receiverLevelImage,
      bio: bio ?? this.bio,
      profileFrameId: profileFrameId ?? this.profileFrameId,
      uuid: uuid ?? this.uuid,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      countryImage: countryImage ?? this.countryImage,
      countryName: countryName ?? this.countryName,
      bubble: bubble ?? this.bubble,
      bubbleId: bubbleId ?? this.bubbleId,
      numberOfFriends: numberOfFriends ?? this.numberOfFriends,
      profileVisitors: profileVisitors ?? this.profileVisitors,
      numberOfFollowings: numberOfFollowings ?? this.numberOfFollowings,
      achievementImages: achievementImages ?? this.achievementImages,
      userTypes: userTypes ?? this.userTypes,
      coloredName: coloredName ?? this.coloredName,
      specialId: specialId ?? this.specialId,
      idImage: idImage ?? this.idImage,
      isCountryHidden: isCountryHidden ?? this.isCountryHidden,
      imageColorEntity: imageColorEntity ?? this.imageColorEntity,
    );
  }

  factory UserInRoomModel.fromMap(Map<String, dynamic> map) {
    final imageColorMap = map['image_color'] is Map
        ? Map<String, dynamic>.from(map['image_color'] as Map)
        : null;

    return UserInRoomModel(
      name: parseValue<String>(map['name'], ''),
      id: parseValue<int>(map['id'], 0),
      wabbleId: parseValue<int>(map['wabble_id'], 0),
      image: parseValue<String>(map['image'], ''),
      frame: parseValue<String>(map['frame'], ''),
      vipLevel: parseValue<int>(map['vip'], 0),
      vipColor: parseValue<String>(map['vnc'], ''),
      vipColorName: parseValue<String>(map['vipColorName'], ''),
      vipImage: parseValue<String>(map['vipImage'], ''),
      senderLevelImage: parseValue<String>(map['sl'], ''),
      receiverLevelImage: parseValue<String>(map['rl'], ''),
      bio: parseValue<String>(map['bio'], ''),
      profileFrameId: parseValue<String>(map['pf'], ''),
      uuid: parseValue<String>(map['uuid'], ''),
      gender: parseValue<int>(map['g'], 0),
      age: parseValue<int>(map['age'], 0),
      countryImage: parseValue<String>(map['cf'], ''),
      countryName: parseValue<String>(map['cn'], ''),
      bubble: parseValue<String>(map['bubble'], ''),
      bubbleId: parseValue<int>(map['bubble_id'], 0),
      numberOfFriends: parseValue<int>(map['nf'], 0),
      profileVisitors: parseValue<int>(map['nv'], 0),
      numberOfFollowings: parseValue<int>(map['nf2'], 0),
      achievementImages: map['achievement_images'] != null
          ? parseValue<List<String>>(map['achievement_images'], [])
          : [],
      userTypes: map['user_types'] != null
          ? parseValue<List<int>>(map['user_types'], [])
          : [],
      coloredName: parseValue<String>(
        map.containsKey('colored_name') ? map['colored_name'] : null,
        '',
      ),
      imageColorEntity: imageColorMap != null && imageColorMap['color'] != null
          ? ImageColorModel.fromJson(imageColorMap)
          : null,
      idImage: parseValue<String>(map['id_image'], ''),
      isCountryHidden: parseValue<bool>(map['country_hidden'], false),
      specialId: parseValue<int>(map['special_id'], 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'id': id,
      'wabble_id': wabbleId,
      'bubble_id': bubbleId,
      'image': image,
      'frame': frame,
      'vip': vipLevel,
      'vipImage': vipImage,
      'vnc': vipColor,
      'vipColorName': vipColorName,
      'sl': senderLevelImage,
      'rl': receiverLevelImage,
      'bio': bio,
      'pf': profileFrameId,
      'uuid': uuid,
      'g': gender,
      'age': age,
      'cf': countryImage,
      'cn': countryName,
      'bubble': bubble,
      'nf': numberOfFriends,
      'nv': profileVisitors,
      'nf2': numberOfFollowings,
      'achievement_images': achievementImages,
      'colored_name': coloredName,
      'user_types': userTypes,
      'country_hidden': isCountryHidden,
      'id_image': idImage,
      'image_color': {
        'color': imageColorEntity?.color,
      },
    };
  }

  @override
  List<Object?> get props => [
        name,
        id,
        wabbleId,
        image,
        frame,
        vipLevel,
        vipImage,
        vipColor,
        vipColorName,
        senderLevelImage,
        receiverLevelImage,
        bio,
        profileFrameId,
        uuid,
        gender,
        age,
        countryImage,
        countryName,
        bubble,
        bubbleId,
        numberOfFriends,
        profileVisitors,
        numberOfFollowings,
        achievementImages,
        userTypes,
        coloredName,
        specialId,
        idImage,
        isCountryHidden,
        imageColorEntity,
      ];

  /// Save as String JSON
  String toRawJson() => jsonEncode(toMap());

  /// Convert back from String JSON
  factory UserInRoomModel.fromRawJson(String str) =>
      UserInRoomModel.fromMap(jsonDecode(str));
}
