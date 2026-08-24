import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/data/model/wabbles_model.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';

class GiftController {
  static final GiftController _instance = GiftController._internal();

  GiftController._internal();

  factory GiftController() => _instance;

  int _giftCounter = 0;

  // Generate unique ID for gifts
  String _generateUniqueId() {
    _giftCounter++;
    return 'gift_${DateTime.now().millisecondsSinceEpoch}_$_giftCounter';
  }

  // Update showTime for a gift by its unique ID
  void updateGiftShowTime(String uniqueId) {
    final giftIndex = normalGiftsToShow.indexWhere(
      (gift) => gift['uniqueId'] == uniqueId,
    );
    if (giftIndex != -1) {
      if (normalGiftsToShow[giftIndex]['showTime'] == "") {
        normalGiftsToShow[giftIndex]['showTime'] =
            DateTime.now().toIso8601String();
        Methods.printLog(
          'GiftController: Updated showTime for gift with ID: $uniqueId',
        );
      }
    }
  }

  Map<String, dynamic> userIntroData = {
    'user_name_intro': '',
    'user_image_intro': '',
    'user_vip_intro': '',
    'wappelImage': '',
    'wappelType': '',
    'wappelKeyName': {},
  };

  List<Map<String, dynamic>> userBannerData = [];
  List<Map<String, dynamic>> normalGiftsToShow = [];

  void enqueueBanner(Map<String, dynamic> banner, String type) {
    banner['bannerType'] = type;
    userBannerData.add(banner);

    // Sort by coins in descending order (highest first)
    userBannerData.sort((a, b) {
      final aCoins = _getCoinsValue(a);
      final bCoins = _getCoinsValue(b);
      return bCoins.compareTo(aCoins); // Descending order
    });

    showNextBanner();
  }

  int _getCoinsValue(Map<String, dynamic> banner) {
    final type = banner['bannerType'];

    switch (type) {
      case 'lucky':
        return Methods().convertFromAbbreviatedString(banner['per'].toString());
      case 'game':
        return Methods().convertFromAbbreviatedString(banner['coins'] ?? "0");
      case 'normal':
        return Methods()
            .convertFromAbbreviatedString(banner['num_gift'] ?? "0");
      default:
        return 0;
    }
  }

// Add method to determine speed based on list length
  String _getBannerSpeed() {
    return userBannerData.length < 5 ? 'normal' : 'fast';
  }

  void showNextBanner() {
    if (userBannerData.isEmpty) return;

    final banner = userBannerData[0];

    // Add speed to banner data
    banner['speed'] = _getBannerSpeed();

    if (banner['bannerType'] == 'normal') {
      di<FetchUserDataBloc>().add(ShowBannerInAppEvent(bannerData: banner));
    } else if (banner['bannerType'] == 'lucky') {
      di<FetchUserDataBloc>().add(ShowBannerInAppEvent(bannerData: banner));
    } else if (banner['bannerType'] == 'game') {
      di<FetchUserDataBloc>().add(ShowBannerInAppEvent(bannerData: banner));
    }
  }

  Future<void> loadMp4Gift({required GiftDataEntity giftData}) async {
    Methods.printLog('GiftController().normalGiftsToShow2 ${giftData.giftImg}');

    if (MyDataModel.getInstance().roomEffects!.showBanner!) {
      if (giftData.showBanner) {
        di<GiftBloc>().add(ShowBannerEvent(show: giftData.showBanner));

        di<GiftBloc>().add(
          UpdateRoomGiftsPriceEvent(price: giftData.roomGiftsPrice),
        );
      } else {
        di<GiftBloc>().add(
          UpdateRoomGiftsPriceEvent(price: giftData.roomGiftsPrice),
        );
      }
    }

    if (MyDataModel.getInstance().roomEffects!.showGift!) {
      di<GiftBloc>().add(
        ShowGiftsEvent(
          pathGift: giftData.giftImg,
          isShowGift: true,
          isFamousGift: giftData.isFamousGift,
          giftType: ShowGiftType.mp4,
        ),
      );
    }
  }

  Future<void> loadAlphaMp4({required GiftDataEntity giftData}) async {
    if (MyDataModel.getInstance().roomEffects!.showBanner!) {
      if (giftData.showBanner) {
        di<GiftBloc>().add(ShowBannerEvent(show: giftData.showBanner));

        di<GiftBloc>().add(
          UpdateRoomGiftsPriceEvent(price: giftData.roomGiftsPrice),
        );
      } else {
        di<GiftBloc>().add(
          UpdateRoomGiftsPriceEvent(price: giftData.roomGiftsPrice),
        );
      }
    }

    if (MyDataModel.getInstance().roomEffects!.showGift!) {
      di<AlphaGiftManagerBloc>().add(
        ShowAlphaGift(
          imgFile: giftData.giftImg,
          isFamousGift: giftData.isFamousGift,
        ),
      );
    }
  }

  Future<void> loadAnimationGift(GiftDataEntity giftData) async {
    if (MyDataModel.getInstance().roomEffects!.showBanner!) {
      if (giftData.showBanner) {
        di<GiftBloc>().add(ShowBannerEvent(show: giftData.showBanner));

        di<GiftBloc>().add(
          UpdateRoomGiftsPriceEvent(price: giftData.roomGiftsPrice),
        );
      } else {
        di<GiftBloc>().add(
          UpdateRoomGiftsPriceEvent(price: giftData.roomGiftsPrice),
        );
      }
    }

    if (MyDataModel.getInstance().roomEffects!.showGift!) {
      di<GiftBloc>().add(
        ShowGiftsEvent(
          pathGift: giftData.giftImg,
          isShowGift: true,
          isFamousGift: giftData.isFamousGift,
          giftType:
              giftData.type == 'svga' ? ShowGiftType.svga : ShowGiftType.vap,
        ),
      );
    }
  }

  userEntro(
    Map<String, dynamic> result,
    Map<String, dynamic> userIntroData,
  ) async {
    WabblesModel? wabble = Methods().getUserWabble(
      result[messageContent]['wabbleId'],
    );

    wabble ??= Methods().getUserWabble(0);

    userIntroData['user_name_intro'] = result[messageContent][userName];
    userIntroData['user_image_intro'] = result[messageContent][userImge];
    userIntroData['wappelImage'] = wabble?.image ?? '';
    userIntroData['wappelType'] = wabble?.imageType ?? '';
    userIntroData['wappelKeyName'] = wabble?.keyJson ?? {};

    final uniqueId = _generateUniqueId();
    final giftDataShow = {
      'uniqueId': uniqueId,
      'pathGift': result[messageContent]['entroImg'],
      'isShowGift': true,
      'isFamousGift': false,
      'giftType': result[messageContent]['entroType'],
      'showTime': "",
      'wappel': {
        'user_name_intro': result[messageContent][userName],
        'user_image_intro': result[messageContent][userImge],
        'wappelImage': wabble?.image ?? '',
        'wappelType': wabble?.imageType ?? '',
        'wappelKeyName': wabble?.keyJson ?? {},
      },
    };

    if (GiftController().normalGiftsToShow.isNotEmpty) {
      GiftController().normalGiftsToShow.removeWhere((gift) {
        final showTimeStr = gift['showTime'] as String?;
        if (showTimeStr != null &&
            showTimeStr.isNotEmpty &&
            showTimeStr != "") {
          try {
            final showTime = DateTime.parse(showTimeStr);
            final diff = DateTime.now().difference(showTime);
            if (diff.inMinutes >= 1) {
              Methods.printLog(
                'ShowGifts: Removing gift ${gift['uniqueId']} (older than 1 min)',
              );
              return true; // remove this record
            }
          } catch (e) {
            Methods.printLog(
              'ShowGifts: Failed to parse showTime for gift ${gift['uniqueId']}, error: $e',
            );
          }
        }
        return false;
      });
    }

    if (GiftController().normalGiftsToShow.isEmpty) {
      ShowEntroWidget.showEntro.value = {
        'user_name_intro': result[messageContent][userName],
        'user_image_intro': result[messageContent][userImge],
        'wappelImage': wabble?.image ?? '',
        'wappelType': wabble?.imageType ?? '',
        'wappelKeyName': wabble?.keyJson ?? {},
      };
    }

    if (GiftController().normalGiftsToShow.isEmpty) {
      GiftController().normalGiftsToShow.add(giftDataShow);
      if (result[messageContent]['entroType'] == ShowGiftType.alpha.name) {
        di<AlphaGiftManagerBloc>().add(
          ShowAlphaGift(
            imgFile: result[messageContent]['entroImg'],
            isIntro: true,
          ),
        );
      } else {
        di<GiftBloc>().add(
          ShowGiftsEvent(
            pathGift: result[messageContent]['entroImg'],
            isShowGift: true,
            isFamousGift: false,
            isShowIntroFullScreen: true,
            giftType: result[messageContent]['entroType'] == 'zz' ||
                    result[messageContent]['entroType'] == 'svga' ||
                    result[messageContent]['entroType'] == 'zzz'
                ? ShowGiftType.svga
                : result[messageContent]['entroType'] == 'vap'
                    ? ShowGiftType.vap
                    : result[messageContent]['entroType'] == 'mp4'
                        ? ShowGiftType.mp4
                        : ShowGiftType.image,
          ),
        );
      }

      userIntroData['user_vip_intro'] = '${result[messageContent]["userVip"]}';
    } else {
      GiftController().normalGiftsToShow.add(giftDataShow);
    }
  }

  showGifts(
    Map<String, dynamic> result,
    String id,
    Future<void> Function({required GiftDataEntity giftData}) loadMp4Gift,
    Future<void> Function(GiftDataEntity giftData) loadAnimationGift,
    Future<void> Function({required GiftDataEntity giftData}) loadAlphaMp4,
    String roomOwnerId,
  ) async {
    try {
      Methods.printLog('ShowGifts: ShowGifts called with result = $result');

      String sendId = result[messageContent][sendIdKey].toString();

      if (sendId == id) {
        RoomData.instance.myCoins.value = result[messageContent]['coins'];
        Methods.printLog(
          'ShowGifts: Updated myCoins = ${RoomData.instance.myCoins.value}',
        );
      }

      final isExp = result[messageContent][isExpensive];
      final isPlural = result[messageContent]["plural"];

      GiftDataEntity giftData = GiftDataEntity(
        giftPrice: result[messageContent]['giftTP'].toString(),
        giftId: result[messageContent]['gift_id'].toString(),
        img: result[messageContent][showGiftKey] ?? "",
        giftBanner: result[messageContent][giftImgKey].toString(),
        giftImg: result[messageContent][showGiftKey] ?? "",
        numberOfGift: result[messageContent][numGift].toString(),
        roomGiftsPrice: result[messageContent][roomGiftsPriceKey].toString(),
        isPlural: isPlural,
        showBanner: isExp,
        type: result[messageContent]['type'].toString(),
        isFamousGift: result[messageContent]['giftType'] == 'famous',
      );

      Methods.printLog('ShowGifts: giftData created: ${giftData.isFamousGift}');

      final giftType = result[messageContent]['type'].toString();

      if (GiftController().normalGiftsToShow.isNotEmpty) {
        GiftController().normalGiftsToShow.removeWhere((gift) {
          final showTimeStr = gift['showTime'] as String?;
          if (showTimeStr != null &&
              showTimeStr.isNotEmpty &&
              showTimeStr != "") {
            try {
              final showTime = DateTime.parse(showTimeStr);
              final diff = DateTime.now().difference(showTime);
              if (diff.inSeconds >= 20) {
                Methods.printLog(
                  'ShowGifts: Removing gift ${gift['uniqueId']} (older than 30 seconds)',
                );
                return true; // remove this record
              }
            } catch (e) {
              Methods.printLog(
                'ShowGifts: Failed to parse showTime for gift ${gift['uniqueId']}, error: $e',
              );
            }
          }
          return false;
        });

        if (GiftController().normalGiftsToShow.isNotEmpty) {
          GiftDataEntity data = GiftDataEntity(
            giftId: '',
            img: '',
            giftBanner: '',
            giftImg: GiftController().normalGiftsToShow[0]['pathGift'],
            numberOfGift: '',
            roomGiftsPrice: '',
            isPlural: false,
            showBanner: false,
            type: GiftController().normalGiftsToShow[0]['giftType'],
            giftPrice: '',
          );

          if (giftType == ShowGiftType.mp4.name) {
            Methods.printLog('ShowGifts: Loading mp4 gift...');
            await loadMp4Gift(giftData: data);
          } else if (giftType == ShowGiftType.svga.name ||
              giftType == ShowGiftType.vap.name) {
            Methods.printLog(
              'ShowGifts: Loading animated gift (svga or vap)...',
            );
            await loadAnimationGift(data);
          } else if (giftType == ShowGiftType.alpha.name) {
            Methods.printLog('ShowGifts: Loading alpha mp4 gift...');
            await loadAlphaMp4(giftData: data);
          } else if (giftType == ShowGiftType.image.name) {
            Methods.printLog('ShowGifts: Loading image gift...');

            di<GiftBloc>().add(
              ShowGiftsEvent(
                pathGift: giftData.giftImg,
                isShowGift: true,
                isFamousGift: giftData.isFamousGift,
                giftType: ShowGiftType.image,
              ),
            );
          } else {
            Methods.printLog('ShowGifts: Unknown gift type: $giftType');
          }
        }
      }

      if (GiftController().normalGiftsToShow.isEmpty) {
        final uniqueId = _generateUniqueId();
        final giftDataShow = {
          'uniqueId': uniqueId,
          'pathGift': result[messageContent]['showGift'],
          'isShowGift': true,
          'isFamousGift': result[messageContent]['giftType'] == 'famous',
          'giftType': giftType,
          'showTime': "",
          'wappel': {
            'user_name_intro': '',
            'user_image_intro': '',
            'wappelImage': '',
            'wappelType': '',
            'wappelKeyName': '',
          },
        };

        if (MyDataModel.getInstance().roomEffects?.showGift == true) {
          GiftController().normalGiftsToShow.add(giftDataShow);
          Methods.printLog(
            'ShowGifts: Gift added to normalGiftsToShow (empty queue): $giftDataShow',
          );
        }
        Methods.printLog('ShowGifts: giftType $giftType');

        if (giftType == ShowGiftType.mp4.name) {
          Methods.printLog('ShowGifts: Loading mp4 gift...');
          await loadMp4Gift(giftData: giftData);
        } else if (giftType == ShowGiftType.svga.name ||
            giftType == ShowGiftType.vap.name) {
          Methods.printLog('ShowGifts: Loading animated gift (svga or vap)...');
          await loadAnimationGift(giftData);
        } else if (giftType == ShowGiftType.alpha.name) {
          Methods.printLog('ShowGifts: Loading alpha mp4 gift...');
          await loadAlphaMp4(giftData: giftData);
        } else {
          Methods.printLog('ShowGifts: Unknown gift type: $giftType');
        }
      } else {
        if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
          di<GiftBloc>().add(const ShowBannerEvent(show: true));
          Methods.printLog('ShowGifts: Banner shown due to full queue');
        }

        if (MyDataModel.getInstance().roomEffects?.showGift == true) {
          final uniqueId = _generateUniqueId();
          final giftDataShow = {
            'uniqueId': uniqueId,
            'pathGift': result[messageContent]['showGift'],
            'isShowGift': true,
            'isFamousGift': result[messageContent]['giftType'] == 'famous',
            'giftType': giftType,
            'showTime': "",
            'wappel': {
              'user_name_intro': '',
              'user_image_intro': '',
              'wappelImage': '',
              'wappelType': '',
              'wappelKeyName': '',
            },
          };

          GiftController().normalGiftsToShow.add(giftDataShow);
          Methods.printLog(
            'ShowGifts: Gift added to queue (not empty): $giftDataShow',
          );
        }
      }
    } catch (e, stack) {
      Methods.printLog('ShowGifts: ERROR in ShowGifts: $e');
      Methods.printLog('ShowGifts: Stack trace:\n$stack');
    }
  }
}
