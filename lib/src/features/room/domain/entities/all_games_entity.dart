import 'package:general/src/core/index.dart';

class AllGamesEntity extends Equatable{
  final List<GamesDataEntity> miniGames;
  final List<GamesDataEntity> fullGames;
  final CredentialsEntity credentials;

  const AllGamesEntity({
    required this.miniGames,
    required this.fullGames,
    required this.credentials,
  });
  
  @override
  List<Object?> get props => [
    fullGames,
    credentials
  ];
}
class CredentialsEntity extends Equatable {
  final String? baishunChannel;
  final String? baishunAppId;

  const CredentialsEntity({
    this.baishunChannel,
    this.baishunAppId,
  });
  @override
  List<Object?> get props => [
    baishunAppId,
    baishunChannel
  ];
}
class GamesDataEntity extends Equatable {
  final int? id;
  final String? name;
  final String? image;
  final String? url;
  final bool? webViewConfig;
  final int? highSafety;

  const GamesDataEntity({
    required this.id,
    required this.name,
    required this.image,
    required this.url,
    this.webViewConfig,
    this.highSafety,
  });
  @override
  List<Object?> get props => [
    id,
    name,
    image,
    url,
    webViewConfig,
    highSafety
  ];
}
