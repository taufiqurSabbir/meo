import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';
import 'package:general/src/features/room/room.dart';
import '../../../auth/data/model/vip_model.dart';

class EnterRoomModel extends Equatable {
  int? id;
  int? ownerId;
  bool? roomPassStatus;
  String? roomName;
  String? roomCover;
  String? roomIntro;
  String? roomPass;
  String? roomBackground;
  String? roomWelcome;
  dynamic giftPrice;
  int? isPK;
  PKModel? pkModel;
  String? mode;
  List<String>? admins;
  String? uuidOwnerRoom;
  int? showPk;
  String roomRule;
  bool? isCommentsClosed;
  String? ownerSpecialId;
  ImageColorEntity? ownerImageColor;
  bool? isCharisma;
  VipCenterModel? vip;
  List<List<int>>? cpIndexs;
  bool? isLive;
  String? ownerName;
  String? ownerImage;
  String? streamType;
  List<dynamic>? mics;

  static EnterRoomModel? _instance;

  EnterRoomModel({
    this.ownerId,
    this.admins,
    this.pkModel,
    this.roomName,
    this.roomCover,
    this.roomIntro,
    this.roomPass,
    this.roomBackground,
    this.roomWelcome,
    this.giftPrice,
    this.isPK,
    this.id,
    this.roomPassStatus,
    this.mode,
    this.uuidOwnerRoom,
    this.showPk,
    this.roomRule = '',
    this.isCommentsClosed,
    this.isCharisma,
    this.vip,
    this.cpIndexs,
    this.mics,
    this.ownerSpecialId,
    this.ownerImageColor,
    this.isLive,
    this.ownerName,
    this.ownerImage,
    this.streamType,
  });

  void copyWith({
    int? id,
    int? ownerId,
    bool? roomPassStatus,
    String? roomName,
    String? roomCover,
    String? roomIntro,
    String? roomPass,
    String? roomBackground,
    String? roomWelcome,
    dynamic giftPrice,
    int? isPK,
    PKModel? pkModel,
    String? mode,
    List<String>? admins,
    String? uuidOwnerRoom,
    int? showPk,
    String? roomRule,
    bool? isCommentsClosed,
    String? ownerSpecialId,
    ImageColorEntity? ownerImageColor,
    bool? isCharisma,
    VipCenterModel? vip,
    List<List<int>>? cpIndexs,
    bool? isLive,
    String? ownerName,
    String? ownerImage,
    String? streamType,
    List<dynamic>? mics,
  }) {
    this.ownerSpecialId = ownerSpecialId ?? this.ownerSpecialId;
    this.ownerImageColor = ownerImageColor ?? this.ownerImageColor;
    this.ownerId = ownerId ?? this.ownerId;
    this.admins = admins ?? this.admins;
    this.pkModel = pkModel ?? this.pkModel;
    this.roomName = roomName ?? this.roomName;
    this.roomCover = roomCover ?? this.roomCover;
    this.roomIntro = roomIntro ?? this.roomIntro;
    this.roomPass = roomPass ?? this.roomPass;
    this.roomBackground = roomBackground ?? this.roomBackground;
    this.roomWelcome = roomWelcome ?? this.roomWelcome;
    this.giftPrice = giftPrice ?? this.giftPrice;
    this.isPK = isPK ?? this.isPK;
    this.id = id ?? this.id;
    this.roomPassStatus = roomPassStatus ?? this.roomPassStatus;
    this.mode = mode ?? this.mode;
    this.uuidOwnerRoom = uuidOwnerRoom ?? this.uuidOwnerRoom;
    this.showPk = showPk ?? this.showPk;
    this.roomRule = roomRule ?? this.roomRule;
    this.isCommentsClosed = isCommentsClosed ?? this.isCommentsClosed;
    this.isCharisma = isCharisma ?? this.isCharisma;
    this.vip = vip ?? this.vip;
    this.cpIndexs = cpIndexs ?? this.cpIndexs;
    this.mics = mics ?? this.mics;
    this.isLive = isLive ?? this.isLive;
    this.ownerName = ownerName ?? this.ownerName;
    this.ownerImage = ownerImage ?? this.ownerImage;
    this.streamType = streamType ?? this.streamType;
  }

  factory EnterRoomModel.fromJson(Map<String, dynamic> json) {
    RoomData.instance.isCharismaVisible.value =
        json['charisma_status'] ?? false;

    EnterRoomModel createInstance() {
      return EnterRoomModel(
        id: parseValue<int>(json['id'], 0),
        ownerId: parseValue<int>(json['owner_id'], 0),
        roomPassStatus: parseValue<bool>(json['password_status'], false),
        roomName: parseValue<String>(json['room_name'], ''),
        roomCover: parseValue<String>(json['room_cover'], ''),
        roomIntro: parseValue<String>(json['room_intro'], ''),
        roomPass: parseValue<String>(json['room_pass'], ''),
        roomBackground: parseValue<String>(json['room_background'], ''),
        roomWelcome: parseValue<String>(json['room_welcome'], ''),
        giftPrice: json['giftPrice'] ?? "0.0",
        isPK: parseValue<int>(json['is_pk'], 0),
        pkModel: json['pk'] != null ? PKModel.fromJson(json['pk']) : null,
        mode: parseValue<String>(json['mode'], ''),
        admins:
            json['admins'] != null ? List<String>.from(json['admins']) : null,
        uuidOwnerRoom: parseValue<String>(json['uuid'], ''),
        showPk: parseValue<int>(json['show_pk'], 0),
        roomRule: parseValue<String>(json['room_rule'], ''),
        isCommentsClosed: parseValue<bool>(json['is_comment_closed'], false),
        ownerSpecialId: parseValue<String>(json['owner_special_id'], ''),
        ownerName: parseValue<String>(json['owner_name'], ''),
        ownerImage: parseValue<String>(json['owner_image'], ''),
        isCharisma: parseValue<bool>(json['charisma_status'], false),
        isLive: parseValue<bool>(json['is_live'], false),
        streamType: parseValue<String>(json['stream_type'], ""),
        vip: json['vip'] != null ? VipCenterModel.fromJson(json['vip']) : null,
        ownerImageColor: json['owner_image_color'] != null
            ? ImageColorModel.fromJson(json['owner_image_color'])
            : null,
        cpIndexs: json['cp_indexs'] != null
            ? (json['cp_indexs'] as List<dynamic>)
                .map((e) =>
                    (e as List<dynamic>).map((item) => item as int).toList())
                .toList()
            : [],
        mics: (json['microphones'] ?? []).map((item) {
          final microphone = MicrophoneBox.fromJson(item);
          return microphone;
        }).toList(),
      );
    }

    if (_instance == null) {
      _instance = createInstance();
    } else {
      _instance!.copyWith(
        id: json['id'] ?? _instance!.id,
        ownerId: json['owner_id'] ?? _instance!.ownerId,
        roomPassStatus: json['password_status'] ?? _instance!.roomPassStatus,
        roomName: json['room_name'] ?? _instance!.roomName,
        roomCover: json['room_cover'] ?? _instance!.roomCover,
        roomIntro: json['room_intro'] ?? _instance!.roomIntro,
        roomPass: json['room_pass'] ?? _instance!.roomPass,
        roomBackground: json['room_background'] ?? _instance!.roomBackground,
        roomWelcome: json['room_welcome'] ?? _instance!.roomWelcome,
        giftPrice: json['giftPrice'] ?? _instance!.giftPrice,
        isPK: json['is_pk'] ?? _instance!.isPK,
        pkModel: json['pk'] != null
            ? PKModel.fromJson(json['pk'])
            : _instance!.pkModel,
        mode: json['mode']?.toString() ?? _instance!.mode,
        admins: json['admins'] != null
            ? List<String>.from(json['admins'])
            : _instance!.admins,
        uuidOwnerRoom: json['uuid'] ?? _instance!.uuidOwnerRoom,
        showPk: json['show_pk'] ?? _instance!.showPk,
        roomRule: json['room_rule'] ?? _instance!.roomRule,
        isCommentsClosed:
            json['is_comment_closed'] ?? _instance!.isCommentsClosed,
        isCharisma: json['charisma_status'] ?? _instance!.isCharisma,
        ownerSpecialId: json['owner_special_id'] ?? _instance!.ownerSpecialId,
        isLive: json['is_live'] ?? _instance!.isLive,
        ownerName: json['owner_name'] ?? _instance!.ownerName,
        ownerImage: json['owner_image'] ?? _instance!.ownerImage,
        streamType: json['stream_type'] ?? _instance!.streamType,
        ownerImageColor: json['owner_image_color'] != null
            ? ImageColorModel.fromJson(json['owner_image_color'])
            : _instance!.ownerImageColor,
        vip: json['vip'] != null
            ? VipCenterModel.fromJson(json['vip'])
            : _instance!.vip,
        cpIndexs: json['cp_indexs'] != null
            ? (json['cp_indexs'] as List<dynamic>)
                .map((e) =>
                    (e as List<dynamic>).map((item) => item as int).toList())
                .toList()
            : _instance!.cpIndexs,
        mics: json['microphones'] != null
            ? (json['microphones'] as List)
                .map((item) => MicrophoneBox.fromJson(item))
                .toList()
            : _instance!.mics,
      );
    }

    return _instance!;
  }

  @override
  List<Object?> get props => [
        ownerId,
        admins,
        pkModel,
        roomName,
        roomCover,
        roomIntro,
        roomPass,
        roomBackground,
        roomWelcome,
        giftPrice,
        isPK,
        id,
        roomPassStatus,
        mode,
        uuidOwnerRoom,
        showPk,
        roomRule,
        isCommentsClosed,
        isCharisma,
        ownerSpecialId,
        ownerImageColor,
        vip,
        cpIndexs,
        mics,
        isLive,
        ownerImage,
        ownerName,
        streamType,
      ];
}

class MicrophoneBox extends Equatable {
  final int? id;
  final String? name;
  final String? img;
  final String? seatCondition;

  const MicrophoneBox({
    this.id,
    this.name,
    this.img,
    this.seatCondition,
  });

  factory MicrophoneBox.fromJson(dynamic json) {
    if (json is String) {
      return MicrophoneBox(seatCondition: json);
    }

    if (json is Map) {
      return MicrophoneBox(
        id: parseValue<int>(json['id'], 0),
        name: parseValue<String>(json['name'], ''),
        img: parseValue<String>(json['img'], ''),
        seatCondition: parseValue<String>(json['seat_condition'], ''),
      );
    }

    return const MicrophoneBox(seatCondition: 'empty');
  }

  @override
  List<Object?> get props => [id, name, img, seatCondition];
}
