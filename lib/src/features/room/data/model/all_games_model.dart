import 'package:general/src/features/room/domain/entities/all_games_entity.dart';

import '../../../../core/utils/methods.dart';

class AllGamesModel extends AllGamesEntity {
  const AllGamesModel({
    required super.miniGames,
    required super.fullGames,
    required super.credentials,
  });

  factory AllGamesModel.fromJson(Map<String, dynamic> json) {
    List<GamesDataModel> miniGames = [];
    List<GamesDataModel> fullGames = [];

    if (json['mini'] != null) {
      miniGames = List<GamesDataModel>.from(
          json['mini'].map((element) => GamesDataModel.fromJson(element)));
    }

    if (json['full'] != null) {
      fullGames = List<GamesDataModel>.from(
          json['full'].map((element) => GamesDataModel.fromJson(element)));
    }

    CredentialsModel credentials = json['credentials'] != null
        ? CredentialsModel.fromJson(json['credentials'])
        : const CredentialsModel();

    return AllGamesModel(
      miniGames: miniGames,
      fullGames: fullGames,
      credentials: credentials,
    );
  }
}

class CredentialsModel extends CredentialsEntity {
  const CredentialsModel({
    super.baishunChannel,
    super.baishunAppId,
  });
  factory CredentialsModel.fromJson(Map<String, dynamic> json) {
    return CredentialsModel(
      baishunChannel: parseValue<String>(json['baishun_channel'], ''),
      baishunAppId: parseValue<String>(json['baishun_app_id'], ''),
    );
  }
}

class GamesDataModel extends GamesDataEntity {
  const GamesDataModel({
    required super.id,
    required super.name,
    required super.image,
    required super.url,
    super.webViewConfig,
    super.highSafety,
  });

  factory GamesDataModel.fromJson(Map<String, dynamic> json) {
    return GamesDataModel(
      id: parseValue<int>(json['id'], 0),
      name: parseValue<String>(json['name'], ''),
      image: parseValue<String>(json['image'], ''),
      url: parseValue<String>(json['url'], ''),
      webViewConfig: parseValue<bool>(json['webView_config'], false),
      highSafety: parseValue<int>(json['high_safety'], 0),
    );
  }
}
