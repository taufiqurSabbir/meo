import 'package:general/src/features/games/domain/entities/game_entity.dart';

import '../../../../core/utils/methods.dart';

class GamesModel extends GamesEntity {
  const GamesModel({
    required super.miniGames,
    required super.fullGames,
    required super.credentials,
  });

  factory GamesModel.fromJson(Map<String, dynamic> json) {
    return GamesModel(
      fullGames: json['full'] != null
          ? List<GameDataModel>.from(
              json['full'].map((v) => GameDataModel.fromJson(v)))
          : null,
      miniGames: json['mini'] != null
          ? List<GameDataModel>.from(
              json['mini'].map((v) => GameDataModel.fromJson(v)))
          : null,
      credentials: json['credentials'] != null
          ? CredentialsModel.fromJson(json['credentials'])
          : null,
    );
  }
}

// Model for Credentials
class CredentialsModel extends CredentialsEntity {
  const CredentialsModel({
    super.baishunChannel,
    super.baishunAppId,
    super.gsp,
  });

  factory CredentialsModel.fromJson(Map<String, dynamic> json) {
    return CredentialsModel(
      baishunChannel: parseValue<String>(json['baishun_channel'], ''),
      baishunAppId: parseValue<String>(json['baishun_app_id'], ''),
      gsp: parseValue<int>(json['baishun_gsp'], 201),
    );
  }
}

class GameDataModel extends GameDataEntity {
  const GameDataModel({
    super.id,
    super.name,
    super.url,
    super.image,
    super.webViewConfig,
    super.highSafety,
    super.high,
    super.inRoom,
    super.isHot,
    super.type,
  });

  factory GameDataModel.fromJson(Map<String, dynamic> json) {
    return GameDataModel(
      id: parseValue<int>(json['id'], 0),
      name: parseValue<String>(json['name'], ''),
      url: parseValue<String>(json['url'], ''),
      image: parseValue<String>(json['image'], ''),
      highSafety: parseValue<int>(json['high_safety'], 0),
      high: parseValue<double>(json['high'], 0.0),
      webViewConfig: parseValue<bool>(json['webView_config'], false),
      inRoom: parseValue<int>(json['in_room'], 0),
      isHot: parseValue<int>(json['is_hot'], 0),
      type: parseValue<int>(json['type'], 0),
    );
  }
}
