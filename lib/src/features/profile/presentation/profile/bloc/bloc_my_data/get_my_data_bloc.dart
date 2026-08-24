import 'dart:convert';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';
import 'package:general/src/features/auth/domain/entities/un_read_counter_entity.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/chats/presentation/group_chat/bloc/group_massage/group_massage_bloc.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_my_data_use_case.dart';
import 'package:general/src/features/profile/domain/profile_use_case/get_user_data_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/disconnect_pusher_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/init_pusher_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_banner_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_close_zego_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_counter_individual_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_game_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_games_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_lucky_box_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_lucky_gift_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_super_boom_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_yallow_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_banner_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_chats_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_counter_individual_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_game_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_close_zego_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_games_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_lucky_box_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_lucky_gift_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_super_boom_banners_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_to_yallow_banners_use_case.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/firebase_controller.dart';
import 'package:general/src/features/room/presentation/yallow_banner/controller/controller.dart';
import 'package:general/src/features/room/room.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../../../../auth/data/model/pusher_credential_model.dart';
import '../../../../../auth/presentation/add_information/bloc/add_information_bloc.dart';
import '../../../../../auth/presentation/splash/pusher_credentials_bloc/pusher_credentials_bloc.dart';

part 'get_my_data_event.dart';

part 'get_my_data_state.dart';

class FetchUserDataBloc extends Bloc<BaseGetMyDataEvent, FetchUserDataState> {
  final FetchMyDataUseCase _fetchMyDataUC;
  final FetchUserDataUseCase _fetchUserDataUC;
  final InitPusherUseCase _initPusherUseCase;
  final SubscribeChatsUseCase _subscribeChatsUseCase;
  final SubscribeGameUseCase _subscribeGameUseCase;
  final SubscribeBannersUseCase _subscribeBannersUseCase;
  final SubscribeLuckyBoxBannersUseCase _subscribeLuckyBoxBannersUseCase;
  final SubscribeCounterIndividualUseCase _subscribeCounterIndividualUseCase;
  final ListenToCounterIndividualUseCase _listenToCounterIndividualUseCase;
  final ListenToBannersUseCase _listenToBannersUseCase;
  final ListenToGameUseCase _listenToGameUseCase;
  final ListenToLuckyBoxBannersUseCase _listenToLuckyBoxBannersUseCase;

  final ListenToGamesBannersUseCase _listenToGamesBannersUseCase;
  final SubscribeGamesBannersUseCase _subscribeGamesBannersUseCase;

  final ListenToLuckyGiftBannersUseCase _listenToLuckyGiftBannersUseCase;
  final SubscribeLuckyGiftBannersUseCase _subscribeLuckyGiftBannersUseCase;

  final ListenToYallowBannersUseCase _listenToYallowBannersUseCase;
  final SubscribeYallowBannersUseCase _subscribeYallowBannersUseCase;

  final ListenToSuperBoomBannersUseCase _listenToSuperBoomBannersUseCase;
  final SubscribeSuperBoomBannersUseCase _subscribeSuperBoomBannersUseCase;

  final ListenToCloseZegoUseCase _listenToCloseZegoUseCase;
  final SubscribeCloseZegoUseCase _subscribeCloseZegoUseCase;

  final DisconnectPusherUseCase _disconnectPusherUseCase;

  FetchUserDataBloc(
    this._fetchMyDataUC,
    this._fetchUserDataUC,
    this._initPusherUseCase,
    this._subscribeChatsUseCase,
    this._subscribeBannersUseCase,
    this._listenToGameUseCase,
    this._subscribeGameUseCase,
    this._subscribeCounterIndividualUseCase,
    this._listenToCounterIndividualUseCase,
    this._listenToBannersUseCase,
    this._listenToLuckyBoxBannersUseCase,
    this._subscribeLuckyBoxBannersUseCase,
    this._listenToGamesBannersUseCase,
    this._subscribeGamesBannersUseCase,
    this._listenToLuckyGiftBannersUseCase,
    this._subscribeLuckyGiftBannersUseCase,
    this._listenToYallowBannersUseCase,
    this._subscribeYallowBannersUseCase,
    this._listenToSuperBoomBannersUseCase,
    this._subscribeSuperBoomBannersUseCase,
    this._listenToCloseZegoUseCase,
    this._subscribeCloseZegoUseCase,
    this._disconnectPusherUseCase,
  ) : super(const FetchUserDataState()) {
    on<FetchMyDataEvent>(_fetchMyDataEvent);
    on<FetchUserEvent>(_fetchUserDataEvent);
    on<UpdateLocalDataEvent>(_updateLocalData);

    //event_pusher
    on<UnReadCounterFriendsEvent>(_unreadCounterFriendsEvent);
    on<UnReadCounterFollowingsEvent>(_unreadCounterFollowingsEvent);
    on<UnReadCounterFollowersEvent>(_unreadCounterFollowersEvent);
    on<UnReadCounterVistorsEvent>(_unreadCounterVistorsEvent);
    on<UnReadCounterMyBagEvent>(_unreadCounterMyBagEvent);
    on<UnReadCounterSystemMessagesEvent>(_unreadCounterSystemMessagesEvent);
    on<ReadCounterFriendsEvent>(_readCounterFriendsEvent);
    on<ReadCounterFollowingsEvent>(_readCounterFollowingsEvent);
    on<ReadCounterFollowersEvent>(_readCounterFollowersEvent);
    on<ReadCounterVistorsEvent>(_readCounterVistorsEvent);
    on<ReadCounterMyBagEvent>(_readCounterMyBagEvent);
    on<ReadCounterSystemMessagesEvent>(_readCounterSystemMessagesEvent);
    on<ReadCounterOfficialMessagesEvent>(_readCounterOfficialMessagesEvent);
    on<ShowBannerInAppEvent>(_showBannerInAppEvent);
    on<ScrollOffsetChangedEvent>(_scrollOffsetChangedEvent);
    on<ResetShowTitleEvent>(_resetTitleEvent);
    on<UpdateCurrentIndexEvent>(_updateCurrentIndex);
    on<UpdateLengthIndicatorEvent>(_updateLengthIndicator);
    on<InitPusherEvents>(_initPusherEvents);
    on<DisConnectPusherEvents>(_disconnectPusherEvents);
    on<UpdatePlayGameEvent>(_updatePlayGameEvent);
    on<ShowTitleEvent>(_showTitleEvent);
  }

  Future<void> _resetTitleEvent(
    ResetShowTitleEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    emit(state.copyWith(showTitle: false));
  }

  Future<void> _showTitleEvent(
    ShowTitleEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    emit(state.copyWith(showTitle: event.show));
  }

  Future<void> _scrollOffsetChangedEvent(
    ScrollOffsetChangedEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    final showTitle = event.offset > 245;
    if (state.showTitle != showTitle) {
      emit(state.copyWith(showTitle: showTitle));
    }
  }

  Future<void> _updateLocalData(
    UpdateLocalDataEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    emit(state.copyWith(
      userEntity: event.userEntity,
    ));
  }

  Future<void> _fetchMyDataEvent(
    FetchMyDataEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    if (event.isLoading == true) {
      emit(state.copyWith(reqState: RequestState.loading));
    }
    final result = await _fetchMyDataUC();
    result.fold(
      (left) {
        emit(
          state.copyWith(
            reqState: handleErrorResponse(left),
            message: NetworkExceptions.getErrorMessage(left),
          ),
        );
      },
      (right) async {
        UserInRoomModel user = UserInRoomModel(
          name: right.data?.name ?? "",
          id: right.data?.id!,
          image: right.data?.profile?.image ?? "",
          frame: right.data?.frame ?? "",
          vipLevel: right.data?.vip1?.level ?? 0,
          senderLevelImage: right.data?.level?.senderImage ?? "",
          receiverLevelImage: right.data?.level?.receiverImage ?? "",
          bio: right.data?.bio ?? "",
          profileFrameId: right.data?.profileFrameId ?? "",
          uuid: right.data?.uuid ?? "",
          gender: right.data?.profile?.gender ?? 0,
          age: right.data?.profile?.age ?? 0,
          countryImage: right.data?.country?.photo ?? "",
          countryName: right.data?.country?.nameEn ?? "",
          numberOfFriends: right.data?.numberOfFriends ?? 0,
          profileVisitors: right.data?.profileVisitors ?? 0,
          numberOfFollowings: right.data?.numberOfFollowings ?? 0,
          vipImage: right.data?.vip1?.img1 ?? "",
          vipColor: right.data?.vip1?.color ?? "",
          vipColorName: right.data?.vip1?.colorName ?? "",
          bubble: right.data?.bubble ?? "",
          achievementImages: right.data?.achievementImages ?? [],
          userTypes: right.data?.userTypes ?? [],
          wabbleId: right.data?.wabbleId ?? -1,
          coloredName: right.data?.imageColorEntity?.color ?? "",
          idImage: right.data?.specialIdImage ?? '',
          imageColorEntity:
              right.data?.imageColorEntity ?? const ImageColorEntity(),
          specialId: right.data?.specialId ?? 0,
          isCountryHidden: right.data?.isCountryHidden ?? false,
        );

        FirebaseController().storeUserData(right.data?.id ?? 0, user);
        // UsersCache().removeUser(user.id ?? -1);
        // UsersCache().setUser(user);

        if (right.data?.uid == null || right.data?.uid?.isEmpty == true) {
          di<AddInformationBloc>().add(
            AddInformationEvent(
              context: navKey.currentState!.context,
              isNavLayout: false,
              isUpdateOnlyUid: true,
            ),
          );
        }
        emit(
          state.copyWith(
            userEntity: right.data ?? const MyDataEntity(),
            reqState: handleLoadedResponse<MyDataEntity>(right.data),
          ),
        );

        if (event.initPusher == true) {
          di<PusherCredentialsBloc>().add(const FetchPusherCredentials());
        }

        _listenToCounterIndividual();
        _listenToBanners();
        _listenToLuckyBoxBanners();
        _listenToGamesBanners();
        _listenToLuckyGiftBanners();
        _listenToYallowBanners();
        _listenToSuperBoomBanners();
        _listenToCloseZego();
        _listenToGame();
      },
    );
  }

  Future<void> _initPusherEvents(
    InitPusherEvents event,
    Emitter<FetchUserDataState> emit,
  ) async {
    // Methods.printLog("******* init pusher *******");
    final result = await _initPusherUseCase(event.pusherData!);
    result.fold((_) => null, (__) async {
      // Methods.printLog("******* init pusher *******");
      await _subscribeChatsUseCase();
      // Methods.printLog("******* init pusher *******");
      await _subscribeCounterIndividualUseCase();
      // Methods.printLog("******* init pusher *******");
      await _subscribeBannersUseCase();
      // Methods.printLog("******* init pusher lucky box banners *******");
      await _subscribeLuckyBoxBannersUseCase();
      // Methods.printLog("******* init pusher games banners *******");
      await _subscribeGamesBannersUseCase();
      // Methods.printLog("******* init pusher lucky gift banners *******");
      await _subscribeLuckyGiftBannersUseCase();
      // Methods.printLog("******* init pusher yallow banners *******");
      await _subscribeYallowBannersUseCase();
      // Methods.printLog("******* init pusher super boom banners *******");
      await _subscribeSuperBoomBannersUseCase();
      // Methods.printLog("******* init pusher close zego *******");
      await _subscribeCloseZegoUseCase();
      // Methods.printLog("******* init pusher Game1*******");
      await _subscribeGameUseCase();
      // Methods.printLog("******* init pusher Game2*******");
      di<GroupMassageBloc>().add(SubscribeGroupChatEvent());
    });
  }

  Future<void> _disconnectPusherEvents(
    DisConnectPusherEvents event,
    Emitter<FetchUserDataState> emit,
  ) async {
    Methods.printLog("******* disconnect pusher *******");
    await _disconnectPusherUseCase();
  }

  Future<void> _fetchUserDataEvent(
    FetchUserEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    if (event.isLoading == true) {
      emit(state.copyWith(reqStateUser: RequestState.loading));
    }
    final result = await _fetchUserDataUC(
      GetUserDataParameter(
        userId: event.userId,
        isVisit: event.isVisit,
      ),
    );

    result.fold(
      (left) {
        emit(
          state.copyWith(
            reqStateUser: handleErrorResponse(left),
            message: NetworkExceptions.getErrorMessage(left),
          ),
        );
      },
      (right) {
        emit(
          state.copyWith(
            otherUserEntity: right.data ?? const UserEntity(),
            reqStateUser: handleLoadedResponse<UserEntity>(right.data),
          ),
        );
      },
    );
  }

  // events pusher
  void _listenToBanners() {
    _listenToBannersUseCase().listen((PusherEvent event) async {
      final Map<String, dynamic> data = jsonDecode(event.data);
      if (kDebugMode) {
        Methods.printLog("banner =====> $data");
      }
      if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
        if (data != {} && data.isNotEmpty) {
          GiftController().enqueueBanner(data, 'normal');
        }
      }
    });
  }

  void _listenToLuckyBoxBanners() {
    _listenToLuckyBoxBannersUseCase().listen((PusherEvent event) {
      final List<dynamic> dataList = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("banner lucky box =====> $dataList");
      }

      if (dataList.isEmpty) return;

      final Map<String, dynamic> data = dataList.first;

      if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
        final Map<String, dynamic> result = {
          "coins": data['coins'],
          "ownerBoxUId": data['boxUId'],
          "ownerBoxName": data['sender']?['s_name'] ?? '',
          "ownerBoxImage": data['sender']?['s_image'] ?? '',
          "ownerRoomId": data['room']?['uuid'] ?? '',
          "room": data['room'] ?? {},
          "ownerBoxSL": data['sender']?['s_sender_level'] ?? 0,
          "ownerBoxRL": data['sender']?['s_receiver_level'] ?? 0,
          "ownerBoxAL": data['ownerBoxAL'] ?? 0,
          "room_type": data['room']['room_type'] ?? 0,
        };

        enqueueLuckyBoxBanner(result); // Use new logic
      }
    });
  }

  void _listenToGamesBanners() {
    _listenToGamesBannersUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("games banner =====> $data");
      }

      if (data.isEmpty) return;

      if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
        GiftController().enqueueBanner(data[messageContent], 'game');
      }
    });
  }

  void _listenToLuckyGiftBanners() {
    _listenToLuckyGiftBannersUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("lucky Gift banner =====> $data");
      }

      if (data.isEmpty) return;

      if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
        GiftController().enqueueBanner(data[messageContent], 'lucky');
      }
    });
  }

  void _listenToYallowBanners() {
    _listenToYallowBannersUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("yallow banner =====> $data");
      }

      if (data.isEmpty) return;

      if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
        if (YallowBannerController().isShowYallowBanner.value) {
          Future.delayed(const Duration(seconds: 1), () async {
            YallowBannerController().roomData = RoomEntity(
              id: data[messageContent]['room']['id'],
              name: data[messageContent]['room']['name'],
              cover: data[messageContent]['room']['cover'],
              ownerId: data[messageContent]['room']['owner']['id'],
              uuidOwnerRoom: data[messageContent]['room']['owner']['uuid'],
              roomBackground: data[messageContent]['room']['background'],
              mode: data[messageContent]['room']['mode'].toString(),
              giftPrice: data[messageContent]['room']['gift_price'].toString(),
              passwordStatus: data[messageContent]['ps'],
              roomType: data[messageContent]['room_type'],
            );
            YallowBannerController().showYallowBannerAnimation(
              senderId: data[messageContent]['uId'],
              message: data[messageContent]['umsg'],
              room: YallowBannerController().roomData,
            );
          });
        } else {
          YallowBannerController().roomData = RoomEntity(
            id: data[messageContent]['room']['id'],
            name: data[messageContent]['room']['name'],
            cover: data[messageContent]['room']['cover'],
            ownerId: data[messageContent]['room']['owner']['id'],
            uuidOwnerRoom: data[messageContent]['room']['owner']['uuid'],
            roomBackground: data[messageContent]['room']['background'],
            mode: data[messageContent]['room']['mode'].toString(),
            giftPrice: data[messageContent]['room']['gift_price'].toString(),
            passwordStatus: data[messageContent]['ps'],
            roomType: data[messageContent]['room_type'],
          );
          YallowBannerController().showYallowBannerAnimation(
            senderId: data[messageContent]['uId'],
            message: data[messageContent]['umsg'],
            room: YallowBannerController().roomData,
          );
        }
      }
    });
  }

  void _listenToSuperBoomBanners() {
    _listenToSuperBoomBannersUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("super boom banner =====> $data");
      }

      if (data.isEmpty) return;

      if (MyDataModel.getInstance().roomEffects?.showBanner == true) {
        SuperBoomController.addBomb(data["endData"]);
      }
    });
  }

  void _listenToCloseZego() {
    _listenToCloseZegoUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("close zego =====> $data");
      }

      if (data.isEmpty) return;

      if (RoomData.instance.inRoom) {
        Methods().exitFromRoom(
          RoomData.instance.room.ownerId.toString(),
          RoomData.instance.room.id!,
          navKey.currentState!.context,
          callback: () {
            LayoutPage.isKeepInRoom.value = false;
            Navigator.popUntil(
              navKey.currentState!.context,
              (route) {
                return route.settings.name == Routes.layout;
              },
            );
          },
        );
      }
    });
  }

  // events pusher
  void _listenToGame() {
    _listenToGameUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);
      if (kDebugMode) {
        Methods.printLog("Game =====> $data");
      }
      if (data.isNotEmpty) {
        add(UpdatePlayGameEvent(
            canPlay: data['can_play'],
            showInviteCode: data['show_invite_code']));
      }
    });
  }

  // events pusher
  void _listenToCounterIndividual() {
    _listenToCounterIndividualUseCase().listen((PusherEvent event) {
      final Map<String, dynamic> data = jsonDecode(event.data);

      if (kDebugMode) {
        Methods.printLog("unread-counter-individual =====> $data");
      }

      switch (data['type']) {
        case "friend":
          add(const UnReadCounterFriendsEvent());
          break;
        case "follow":
          add(const UnReadCounterFollowingsEvent());
          break;
        case "follower":
          add(const UnReadCounterFollowersEvent());
          break;
        case "system-messages":
          add(const UnReadCounterSystemMessagesEvent());
          break;
        case "visit-profile":
          add(const UnReadCounterVistorsEvent());
          break;
        case "mybag":
          add(const UnReadCounterMyBagEvent());
          break;
      }
    });
  }

  Future<void> _showBannerInAppEvent(
    ShowBannerInAppEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    emit(
      state.copyWith(bannerData: event.bannerData),
    );
  }

  Future<void> _unreadCounterFriendsEvent(
    UnReadCounterFriendsEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(
        friend: unreadCounterEntity.friend + 1,
      );
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  ////////////////// update can play game room
  Future<void> _updatePlayGameEvent(
    UpdatePlayGameEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    MyDataModel.updateInstance(
        gameAvailable: event.canPlay, showInvitationCode: event.showInviteCode);
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _unreadCounterFollowingsEvent(
    UnReadCounterFollowingsEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(
        followeds: unreadCounterEntity.followeds + 1,
      );

      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _unreadCounterFollowersEvent(
    UnReadCounterFollowersEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;

    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(
        followers: unreadCounterEntity.followers + 1,
      );
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _unreadCounterVistorsEvent(
    UnReadCounterVistorsEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(
        visitor: unreadCounterEntity.visitor + 1,
      );
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _unreadCounterMyBagEvent(
    UnReadCounterMyBagEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(
        myBag: unreadCounterEntity.myBag + 1,
      );
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  // Future<void> _unreadCounterMallEvent(
  //   UnReadCounterMallEvent event,
  //   Emitter<GetUserDataState> emit,
  // ) async {
  //   UnreadCounterEntity? unreadCounterEntity =
  //       MyDataModel.getInstance().unreadCounterEntity;
  //   if (unreadCounterEntity != null) {
  //     UnreadCounterEntity model = unreadCounterEntity.copyWith(
  //       mall: unreadCounterEntity.mall + 1,
  //     );
  //     MyDataModel.updateInstance(unreadCounterEntity: model);
  //   }
  //   emit(
  //     state.copyWith(userEntity: MyDataModel.getInstance()),
  //   );
  // }

  Future<void> _unreadCounterSystemMessagesEvent(
    UnReadCounterSystemMessagesEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(
        systemMessage: unreadCounterEntity.systemMessage + 1,
      );
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  // Future<void> _unreadCounterOfficialMessagesEvent(
  //   UnReadCounterOfficialMessagesEvent event,
  //   Emitter<GetUserDataState> emit,
  // ) async {
  //   UnreadCounterEntity? unreadCounterEntity =
  //       MyDataModel.getInstance().unreadCounterEntity;
  //   if (unreadCounterEntity != null) {
  //     UnreadCounterEntity model = unreadCounterEntity.copyWith(
  //       officialMessage: unreadCounterEntity.officialMessage + 1,
  //     );
  //     MyDataModel.updateInstance(unreadCounterEntity: model);
  //   }
  //   emit(
  //     state.copyWith(userEntity: MyDataModel.getInstance()),
  //   );
  // }

  Future<void> _readCounterFriendsEvent(
    ReadCounterFriendsEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(friend: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _readCounterFollowingsEvent(
    ReadCounterFollowingsEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(followeds: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _readCounterFollowersEvent(
    ReadCounterFollowersEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(followers: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _readCounterVistorsEvent(
    ReadCounterVistorsEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(visitor: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _readCounterMyBagEvent(
    ReadCounterMyBagEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model = unreadCounterEntity.copyWith(myBag: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  // Future<void> _readCounterMallEvent(
  //   ReadCounterMallEvent event,
  //   Emitter<GetUserDataState> emit,
  // ) async {
  //   UnreadCounterEntity? unreadCounterEntity =
  //       MyDataModel.getInstance().unreadCounterEntity;
  //   if (unreadCounterEntity != null) {
  //     UnreadCounterEntity model = unreadCounterEntity.copyWith(mall: 0);
  //     MyDataModel.updateInstance(unreadCounterEntity: model);
  //   }
  //   emit(
  //     state.copyWith(userEntity: MyDataModel.getInstance()),
  //   );
  // }

  Future<void> _readCounterSystemMessagesEvent(
    ReadCounterSystemMessagesEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model =
          unreadCounterEntity.copyWith(systemMessage: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  Future<void> _readCounterOfficialMessagesEvent(
    ReadCounterOfficialMessagesEvent event,
    Emitter<FetchUserDataState> emit,
  ) async {
    UnreadCounterEntity? unreadCounterEntity =
        MyDataModel.getInstance().unreadCounterEntity;
    if (unreadCounterEntity != null) {
      UnreadCounterEntity model =
          unreadCounterEntity.copyWith(officialMessage: 0);
      MyDataModel.updateInstance(unreadCounterEntity: model);
    }
    emit(
      state.copyWith(userEntity: MyDataModel.getInstance()),
    );
  }

  void _updateCurrentIndex(
      UpdateCurrentIndexEvent event, Emitter<FetchUserDataState> emit) {
    emit(state.copyWith(currentIndex: event.newIndex));
  }

  void _updateLengthIndicator(
      UpdateLengthIndicatorEvent event, Emitter<FetchUserDataState> emit) {
    emit(state.copyWith(lengthIndicator: event.length));
  }

  ///suppose for the chat counter
// Future<void> _readCounterSystemMessagesEvent(
//   ReadCounterSystemMessagesEvent event,
//   Emitter<FetchUserDataState> emit,
// ) async {
//   UnreadCounterEntity? unreadCounterEntity =
//       MyDataModel.getInstance().unreadCounterEntity;
//   if (unreadCounterEntity != null) {
//     UnreadCounterEntity model =
//         unreadCounterEntity.copyWith(systemMessage: 0);
//     MyDataModel.updateInstance(unreadCounterEntity: model);
//   }
//   emit(
//     state.copyWith(userEntity: MyDataModel.getInstance()),
//   );
// }
//
// Future<void> _readCounterOfficialMessagesEvent(
//     UnReadCounterChatsMessagesEvent event,
//   Emitter<FetchUserDataState> emit,
// ) async {
//   UnreadCounterEntity? unreadCounterEntity =
//       MyDataModel.getInstance().unreadCounterEntity;
//   if (unreadCounterEntity != null) {
//     UnreadCounterEntity model =
//         unreadCounterEntity.copyWith(officialMessage: 0);
//     MyDataModel.updateInstance(unreadCounterEntity: model);
//   }
//   emit(
//     state.copyWith(userEntity: MyDataModel.getInstance()),
//   );
// }
}
