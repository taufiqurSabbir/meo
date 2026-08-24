import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/cache/image_cache_manager.dart';
import 'package:general/src/features/reels/domain/use_case/delete_reel_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/get_my_reels_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/get_reels_use_case.dart';
import 'package:general/src/features/reels/domain/use_case/update_reel_description_use_case.dart';

part 'get_reels_event.dart';
part 'get_reels_state.dart';

class GetReelsBloc extends Bloc<BaseGetReelsEvent, GetReelsState> {
  final GetReelsUseCase useCase;
  final GetOneReelsUseCase getOneReelsUseCase;
  final GetMyReelsUseCase myReelsUseCase;
  final UpdateReelDescriptionUseCase updateReelDescriptionUseCase;
  final DeleteReelUseCase deleteReelUseCase;

  GetReelsBloc(this.useCase, this.getOneReelsUseCase, this.myReelsUseCase,
      this.updateReelDescriptionUseCase, this.deleteReelUseCase)
      : super(GetReelsState(
          scrollCtrl: PageController(),
          followingScrollCtrl: PageController(),
          myReelsScrollCtrl: PageController(),
          myReelsGrideViewScrollController: ScrollController(),
          isMute: false,
          isSeeking: false,
          readMore: false,
          height: 20.0,
          likeHeight: 0.0,
          likeWidth: 0.0,
          videoControllers: const {},
          followingVideoControllers: const {},
          myReelsVideoControllers: const {},
        )) {
    on<GetReelsEvent>(_getReelsEvent);
    on<OnRefreshReelsEvent>(_onRefreshEvent);
    on<GetFollowingReelsEvent>(_getFollowingReelsEvent);
    on<GetOneReelEvent>(_getOneReelEvent);
    on<LocalMakeCommentsEvent>(_localMakeCommentsEvent);
    on<GetMoreReelsEvent>(_getMoreReelsEvent);
    on<LocalAddReelEvent>(_localAddReelEvent);
    on<PageChangedEvent>(_pageChangedEvent);
    on<PlayTappedReelEvent>(_playTappedReelEvent);
    on<DisposeControllersEvent>(_disposeControllersEvent);
    on<InitializeControllersEvent>(_initializeControllersEvent);
    on<ToggleLikeEvent>(_toggleLikeEvent);
    on<ToggleFollowEvent>(_toggleFollowEvent);
    on<AnimateLikeEvent>(_animateLikeEvent);
    on<SeekVideoEvent>(_seekVideoEvent);
    on<AddListenerMyReelsWithoutControllerEvent>(
        _listenerMyReelsWithoutController);
    on<ToggleReadMoreEvent>((event, emit) {
      emit(state.copyWith(
          readMore: !state.readMore, height: state.readMore ? 80.0 : null));
    });
    on<VideoProgressUpdatedEvent>((event, emit) {
      if (event.filter == ReelsType.following) {
        emit(state.copyWith(followingVideoPosition: event.position));
      } else if (event.filter == ReelsType.myReels) {
        emit(state.copyWith(myReelsVideoPosition: event.position));
      } else {
        emit(state.copyWith(videoPosition: event.position));
      }
    });
    on<UpdateIsSeekEvent>((event, emit) {
      emit(state.copyWith(isSeeking: event.isSeeking));
    });
    on<CurrentReelCommentsViewedEvent>((event, emit) {
      emit(state.copyWith(currentReelCommentsViewed: event.reel));
    });
    on<UpdateBottomPaddingEvent>((event, emit) {
      emit(state.copyWith(
          bottomPadding: event.padding,
          isCommentsOpened: event.padding != 0.0));
    });

    on<LocalMakeLikeEvent>((event, emit) async {
     
    });

    on<GetMyReels>(_getMyReelsEvent);
    on<UpdateReelEvent>(_editReelDescription);
    on<DeleteReelEvent>(_deleteReel);
    on<RemoveListenerEvent>(_removeEventListener);
    on<AddListenerEvent>(_addEventListener);
  }

  Future<void> _initializeControllerForPage(int pageIndex) async {
    final reels = state.reelsList.toList(); // Convert Set to List for indexing
    if (pageIndex < 0 || pageIndex >= reels.length) return;
    final videoUrl = reels[pageIndex].url;
    if (videoUrl == null || videoUrl.isEmpty) return;
    final file = await DefaultCacheManager().getSingleFile(videoUrl);
    final controller = VideoPlayerController.file(file);

    controller.addListener(() {
      if (di<LayoutBloc>().state.currentIndex != 1) {
        _pauseAndDisposeController(state.currentIndex, ReelsType.forYou);
      }
      if (controller.value.position == controller.value.duration) {
        controller.seekTo(Duration.zero);
        controller.play();
      }
      emit(state.copyWith(videoPosition: controller.value.position));
    });

    await controller.initialize();
    controller.play();
    final updatedControllers =
        Map<int, VideoPlayerController>.from(state.videoControllers);
    updatedControllers[pageIndex] = controller;

    emit(state.copyWith(
      videoControllers: updatedControllers,
      videoDuration: controller.value.duration,
      readMore: false,
    ));
  }

  Future<void> _initializeFollowingControllerForPage(int pageIndex) async {
    final followingReels =
        state.followingReelsList.toList(); // Convert Set to List for indexing
    if (pageIndex < 0 || pageIndex >= followingReels.length) return;
    final videoUrl = followingReels[pageIndex].url;
    if (videoUrl == null || videoUrl.isEmpty) return;
    final file = await DefaultCacheManager().getSingleFile(videoUrl);
    final controller = VideoPlayerController.file(file);

    controller.addListener(() {
      if (di<LayoutBloc>().state.currentIndex != 1) {
        _pauseAndDisposeController(
            state.currentFollowingIndex, ReelsType.following);
      }
      if (controller.value.position == controller.value.duration) {
        controller.seekTo(Duration.zero);
        controller.play();
      }
      emit(state.copyWith(followingVideoPosition: controller.value.position));
    });

    await controller.initialize();
    controller.play();
    final updatedControllers =
        Map<int, VideoPlayerController>.from(state.followingVideoControllers);
    updatedControllers[pageIndex] = controller;

    emit(state.copyWith(
      followingVideoControllers: updatedControllers,
      followingVideoDuration: controller.value.duration,
      readMore: false,
    ));
  }

  //////////////////////
  Future<void> _initializeMyReelsControllerForPage(int pageIndex) async {
    if (pageIndex < 0 || pageIndex >= state.myReelsList.length) return;
    final videoUrl = state.myReelsList.toList()[pageIndex].url;
    if (videoUrl == null || videoUrl.isEmpty) return;
    final file = await DefaultCacheManager().getSingleFile(videoUrl);
    final controller = VideoPlayerController.file(file);

    controller.addListener(() {
      if (controller.value.position == controller.value.duration) {
        controller.seekTo(Duration.zero);
        controller.play();
      }
      emit(state.copyWith(myReelsVideoPosition: controller.value.position));
    });
    await controller.initialize();
    controller.play();
    final updatedControllers =
        Map<int, VideoPlayerController>.from(state.followingVideoControllers);
    updatedControllers[pageIndex] = controller;
    emit(state.copyWith(
      myReelsVideoControllers: updatedControllers,
      myReelsVideoDuration: controller.value.duration,
      readMore: false,
    ));
  }

  void _pauseAndDisposeController(int pageIndex, ReelsType filter) {
    Methods.printLog(
        'PauseDispose [1] - Triggered for pageIndex=$pageIndex, filter=$filter');

    if (filter == ReelsType.following) {
      Methods.printLog('PauseDispose [2] - Targeting following controllers');

      if (state.followingVideoControllers.containsKey(pageIndex)) {
        Methods.printLog(
            'PauseDispose [3] - Found controller at index $pageIndex in followingVideoControllers');

        state.followingVideoControllers[pageIndex]?.pause();
        state.followingVideoControllers[pageIndex]?.dispose();

        final updatedFollowingControllers =
            Map<int, VideoPlayerController>.from(
                state.followingVideoControllers);
        updatedFollowingControllers.remove(pageIndex);

        emit(
          state.copyWith(
            followingVideoControllers: updatedFollowingControllers,
            readMore: false,
          ),
        );

        Methods.printLog(
            'PauseDispose [4] - Disposed and removed controller from followingVideoControllers');
      } else {
        Methods.printLog(
            'PauseDispose [5] - No controller found at index $pageIndex in followingVideoControllers');
      }
    } else if (filter == ReelsType.myReels) {
      Methods.printLog('PauseDispose [6] - Targeting myReels controllers');

      if (state.myReelsVideoControllers.containsKey(pageIndex)) {
        Methods.printLog(
            'PauseDispose [7] - Found controller at index $pageIndex in myReelsVideoControllers');

        state.myReelsVideoControllers[pageIndex]?.pause();
        state.myReelsVideoControllers[pageIndex]?.dispose();

        final updatedMyReelsControllers =
            Map<int, VideoPlayerController>.from(state.myReelsVideoControllers);
        updatedMyReelsControllers.remove(pageIndex);

        emit(
          state.copyWith(
            myReelsVideoControllers: updatedMyReelsControllers,
            readMore: false,
          ),
        );

        Methods.printLog(
            'PauseDispose [8] - Disposed and removed controller from myReelsVideoControllers');
      } else {
        Methods.printLog(
            'PauseDispose [9] - No controller found at index $pageIndex in myReelsVideoControllers');
      }
    } else {
      Methods.printLog(
          'PauseDispose [10] - Targeting general (forYou) controllers');

      if (state.videoControllers.containsKey(pageIndex)) {
        Methods.printLog(
            'PauseDispose [11] - Found controller at index $pageIndex in videoControllers');

        state.videoControllers[pageIndex]?.pause();
        state.videoControllers[pageIndex]?.dispose();

        final updatedControllers =
            Map<int, VideoPlayerController>.from(state.videoControllers);
        updatedControllers.remove(pageIndex);

        emit(
          state.copyWith(
            videoControllers: updatedControllers,
            readMore: false,
          ),
        );

        Methods.printLog(
            'PauseDispose [12] - Disposed and removed controller from videoControllers');
      } else {
        Methods.printLog(
            'PauseDispose [13] - No controller found at index $pageIndex in videoControllers');
      }
    }

    Methods.printLog('PauseDispose [14] - Done');
  }

  Future<void> _getReelsEvent(
    GetReelsEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    final shouldLoad = state.requestState != RequestState.loading;

    if (!shouldLoad) return;

    if (event.isLoading == true) {
      emit(state.copyWith(requestState: RequestState.loading));
    }

    final result = await useCase(ReelParam(page: state.currentPagination));

    await result.fold((failure) async {
      emit(state.copyWith(
        message: NetworkExceptions.getErrorMessage(failure),
        requestState: handleErrorResponse(failure),
      ));
    }, (success) async {
      final newReels = success.data ?? [];
      final updatedList = {...state.reelsList, ...newReels}.toList();

      /* await */ _cacheReelAssets(updatedList);

      final updatedReels = handlePaginationResponse<ReelsEntity>(
        result: success.data,
        currentList: state.reelsList.toList(),
        currentPage: state.currentPagination,
      );

      emit(state.copyWith(
        reelsList: updatedReels.toSet(),
        lastPage: success.paginates?.lastPage ?? 1,
        requestState: handleLoadedResponse(success.data),
      ));

      if (event.onRefresh) {
        emit(state.copyWith(videoControllers: const {}));
        add(const PageChangedEvent(0, ReelsType.forYou, false));
      }

      if (event.initializeControllers) {
        add(const InitializeControllersEvent());
        add(const PageChangedEvent(0, ReelsType.forYou, false));
      }
    });
  }

  Future<void> _getFollowingReelsEvent(
    GetFollowingReelsEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    final shouldLoad = state.requestFollowingState != RequestState.loading;

    if (!shouldLoad) return;

    if (event.isLoading == true) {
      emit(state.copyWith(requestFollowingState: RequestState.loading));
    }

    final result = await useCase(ReelParam(
      page: state.currentFollowingPagination,
      filter: "following",
    ));

    await result.fold((failure) async {
      emit(state.copyWith(
        followingMessage: NetworkExceptions.getErrorMessage(failure),
        requestFollowingState: handleErrorResponse(failure),
      ));
    }, (success) async {
      final newReels = success.data ?? [];
      final updatedList = [...state.followingReelsList, ...newReels];

      /* await */ _cacheReelAssets(updatedList);

      final updatedReels = handlePaginationResponse<ReelsEntity>(
        result: success.data,
        currentList: state.followingReelsList.toList(),
        currentPage: state.currentFollowingPagination,
      );

      emit(state.copyWith(
        followingReelsList: updatedReels.toSet(),
        lastFollowingPage: success.paginates?.lastPage ?? 1,
        requestFollowingState: handleLoadedResponse(success.data),
      ));

      if (event.onRefresh) {
        emit(state.copyWith(followingVideoControllers: const {}));
        add(const PageChangedEvent(0, ReelsType.following, false));
      }
    });
  }

  Future<void> _cacheReelAssets(List<ReelsEntity> reels) async {
    final isWifi = await isConnectedViaWifi();

    if (!isWifi) return; // ⛔️ If there's no WiFi, do nothing

    final videoUrls = <String>{};
    const int videoLimit = 1;

    for (final reel in reels) {
      if (reel.url != null &&
          reel.url!.isNotEmpty &&
          !videoUrls.contains(reel.url) &&
          videoUrls.length < videoLimit) {
        try {
          await DefaultCacheManager().getSingleFile(reel.url!);
          videoUrls.add(reel.url??"");
        } catch (e) {
          // print('Video cache error: $e');
        }
      }

      if (videoUrls.length >= videoLimit) break;
    }
  }

/* 
  Future<void> _cacheReelAssets(List<ReelsEntity> reels) async {
    final isWifi = await isConnectedViaWifi();

    final assetCacheManager = AssetCacheManager();
    final videoUrls = <String>{};
    final frameUrls = <String>{};

    int videoLimit = 5;
    int frameLimit = isWifi ? 5 : 3;

    for (int i = 0; i < reels.length; i++) {
      final reel = reels[i];

      if (reel.url != null &&
          reel.url!.isNotEmpty &&
          !videoUrls.contains(reel.url) &&
          videoUrls.length < videoLimit) {
        try {
          await DefaultCacheManager().getSingleFile(reel.url!);
          videoUrls.add(reel.url ?? "");
        } catch (e) {
          //
        }
      }

      if (reel.subFrame != null &&
          reel.subFrame!.isNotEmpty &&
          !frameUrls.contains(reel.subFrame) &&
          frameUrls.length < frameLimit) {
        try {
          await assetCacheManager.getCachedAsset(reel.subFrame!);
          frameUrls.add(reel.subFrame ?? "");
        } catch (e) {
          //
        }
      }

      if (videoUrls.length >= videoLimit && frameUrls.length >= frameLimit) {
        break;
      }
    }
  }
 */
  Future<bool> isConnectedViaWifi() async {
    final connectivityResults = await Connectivity().checkConnectivity();

    if (connectivityResults.contains(ConnectivityResult.wifi)) {
      return true;
    } else if (connectivityResults.contains(ConnectivityResult.mobile)) {
      return false;
    } else {
      return false;
    }
  }

  Future<void> _getOneReelEvent(
    GetOneReelEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    emit(state.copyWith(requestState: RequestState.loading));
    final result = await getOneReelsUseCase(event.param);

    result.fold((failure) {
      emit(state.copyWith(
        message: NetworkExceptions.getErrorMessage(failure),
        requestState: handleErrorResponse(failure),
      ));
    }, (success) {
      di<GetReelsBloc>().add(LocalAddReelEvent(success.data as ReelsEntity));
      emit(state.copyWith(
        currentReel: success.data,
        requestState: handleLoadedResponse<ReelsEntity>(success.data),
      ));
    });
  }

  Future<void> _localMakeCommentsEvent(
    LocalMakeCommentsEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      final List<ReelsEntity> reelsList = List.of(state.followingReelsList);
      final ReelsEntity theReel = reelsList.firstWhere(
        (element) => event.param.reelId == element.id.toString(),
      );
      final updatedReel =
          theReel.copyWith(commentCount: (theReel.commentCount! + 1));
      final reelIndex = reelsList.indexOf(theReel);
      reelsList[reelIndex] = updatedReel;
      emit(state.copyWith(followingReelsList: reelsList.toSet()));

      // to handle add the comment locally in the same reel in the reels list
      final List<ReelsEntity> otherReelsList = List.of(state.reelsList);
      ReelsEntity? anotherReel;
      for (var reel in otherReelsList) {
        if (event.param.reelId == reel.id.toString()) {
          anotherReel = reel;
          break;
        }
      }
      if (anotherReel != null) {
        final updatedAnotherReel =
            anotherReel.copyWith(commentCount: (anotherReel.commentCount! + 1));
        final reelIndex = otherReelsList.indexOf(anotherReel);
        otherReelsList[reelIndex] = updatedAnotherReel;
        emit(state.copyWith(reelsList: otherReelsList.toSet()));
      }
    } else if (event.filter == ReelsType.myReels) {
      final List<ReelsEntity> reelsList = List.of(state.myReelsList);
      final ReelsEntity theReel = reelsList.firstWhere(
        (element) => event.param.reelId == element.id.toString(),
      );
      final updatedReel =
          theReel.copyWith(commentCount: (theReel.commentCount! + 1));
      final reelIndex = reelsList.indexOf(theReel);
      reelsList[reelIndex] = updatedReel;
      emit(state.copyWith(myReelsList: reelsList.toSet()));

      // to handle add the comment locally in the same reel in the reels list
      final List<ReelsEntity> otherReelsList = List.of(state.reelsList);
      ReelsEntity? anotherReel;
      for (var reel in otherReelsList) {
        if (event.param.reelId == reel.id.toString()) {
          anotherReel = reel;
          break;
        }
      }
      if (anotherReel != null) {
        final updatedAnotherReel =
            anotherReel.copyWith(commentCount: (anotherReel.commentCount! + 1));
        final reelIndex = otherReelsList.indexOf(anotherReel);
        otherReelsList[reelIndex] = updatedAnotherReel;
        emit(state.copyWith(reelsList: otherReelsList.toSet()));
      }

      // to handle add the comment locally in the same reel in the following reels list
      final List<ReelsEntity> followingReelsList =
          List.of(state.followingReelsList);
      ReelsEntity? anotherFollowingReel;
      for (var reel in followingReelsList) {
        if (event.param.reelId == reel.id.toString()) {
          anotherFollowingReel = reel;
          break;
        }
      }
      if (anotherFollowingReel != null) {
        final updatedAnotherReel = anotherFollowingReel.copyWith(
            commentCount: (anotherFollowingReel.commentCount! + 1));
        final reelIndex = followingReelsList.indexOf(anotherFollowingReel);
        followingReelsList[reelIndex] = updatedAnotherReel;
        emit(state.copyWith(followingReelsList: followingReelsList.toSet()));
      }
    }
    ///////////////////////
    else {
      final List<ReelsEntity> reelsList = List.of(state.reelsList);
      final ReelsEntity theReel = reelsList.firstWhere(
        (element) => event.param.reelId == element.id.toString(),
      );
      final updatedReel =
          theReel.copyWith(commentCount: (theReel.commentCount! + 1));
      final reelIndex = reelsList.indexOf(theReel);
      reelsList[reelIndex] = updatedReel;
      emit(state.copyWith(reelsList: reelsList.toSet()));

      // to handle add the comment locally in the same reel in the following reels list
      final List<ReelsEntity> otherReelsList =
          List.of(state.followingReelsList);
      ReelsEntity? anotherReel;
      for (var reel in otherReelsList) {
        if (event.param.reelId == reel.id.toString()) {
          anotherReel = reel;
          break;
        }
      }
      if (anotherReel != null) {
        final updatedAnotherReel =
            anotherReel.copyWith(commentCount: (anotherReel.commentCount! + 1));
        final reelIndex = otherReelsList.indexOf(anotherReel);
        otherReelsList[reelIndex] = updatedAnotherReel;
        emit(state.copyWith(followingReelsList: otherReelsList.toSet()));
      }
    }
  }

  Future<void> _getMoreReelsEvent(
    GetMoreReelsEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      if (state.currentFollowingPagination < state.lastFollowingPage) {
        final int nextPage = state.currentFollowingPagination + 1;
        emit(state.copyWith(currentFollowingPagination: nextPage));
        add(const GetFollowingReelsEvent(isLoading: false));
      }
    } else if (event.filter == ReelsType.myReels) {
      if (state.currentMyReelsPagination < state.lastMyReelsPage) {
        final int nextPage = state.currentMyReelsPagination + 1;
        emit(state.copyWith(currentMyReelsPagination: nextPage));
        add(GetMyReels(isLoading: false, userId: event.userId));
      }
    } else {
      if (state.currentPagination < state.lastPage) {
        final int nextPage = state.currentPagination + 1;
        emit(state.copyWith(currentPagination: nextPage));
        add(const GetReelsEvent(isLoading: false));
      }
    }
  }

  Future<void> _localAddReelEvent(
    LocalAddReelEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    final List<ReelsEntity> updatedReelsList = List.of(state.reelsList);
    updatedReelsList.insert(0, event.newReel);
    emit(
      state.copyWith(
          reelsList: updatedReelsList.toSet(),
          requestState: RequestState.loaded),
    );
    add(const PageChangedEvent(0, ReelsType.forYou, false));
    add(const InitializeControllersEvent());
  }

  Future<void> _pageChangedEvent(
    PageChangedEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    Methods.printLog('PageChangedEvent [1] - Triggered');
    Methods.printLog('PageChangedEvent [2] - Event Data: '
        'newIndex=${event.newIndex}, '
        'filter=${event.filter}, '
        'isFilterChanged=${event.isFilterChanged}, '
        'userId=${event.userId}');

    Methods.printLog('PageChangedEvent [3] - State Before Change: '
        'currentIndex=${state.currentIndex}, '
        'currentMyReelsIndex=${state.currentMyReelsIndex}, '
        'currentFollowingIndex=${state.currentFollowingIndex}');

    if (event.isFilterChanged) {
      Methods.printLog('PageChangedEvent [4] - Filter Changed Detected');
      if (event.filter == ReelsType.following) {
        Methods.printLog(
            'PageChangedEvent [5] - Pausing all general controllers');
        final updatedControllers =
            Map<int, VideoPlayerController>.from(state.videoControllers);
        updatedControllers.forEach((key, controller) {
          controller.pause();
        });

        emit(state.copyWith(videoControllers: const {}));
      } else {
        Methods.printLog(
            'PageChangedEvent [6] - Pausing all following controllers');
        final updatedFollowingControllers =
            Map<int, VideoPlayerController>.from(
                state.followingVideoControllers);
        updatedFollowingControllers.forEach((key, controller) {
          controller.pause();
        });

        emit(state.copyWith(followingVideoControllers: const {}));
      }
    }

    if (event.filter == ReelsType.following) {
      Methods.printLog('PageChangedEvent [7] - Handling Following Reels');
      _pauseAndDisposeController(state.currentFollowingIndex, event.filter);
      await _initializeFollowingControllerForPage(event.newIndex);
      emit(state.copyWith(currentFollowingIndex: event.newIndex));
      Methods.printLog(
          'PageChangedEvent [8] - Updated currentFollowingIndex to ${event.newIndex}');

      if (event.newIndex == state.followingReelsList.length - 1 &&
          state.currentFollowingPagination < state.lastFollowingPage) {
        Methods.printLog(
            'PageChangedEvent [9] - Reached end of list, requesting more following reels');
        add(GetMoreReelsEvent(event.filter));
      }
    }
    else if (event.filter == ReelsType.myReels) {
      Methods.printLog('PageChangedEvent [10] - Handling My Reels');
      _pauseAndDisposeController(state.currentMyReelsIndex, event.filter);
      await _initializeMyReelsControllerForPage(event.newIndex);

      emit(state.copyWith(currentMyReelsIndex: event.newIndex));
      Methods.printLog(
          'PageChangedEvent [11] - Updated currentMyReelsIndex to ${event.newIndex}');

      if (event.newIndex == state.myReelsList.length - 1 &&
          state.currentMyReelsPagination < state.lastMyReelsPage) {
        Methods.printLog(
            'PageChangedEvent [12] - Reached end of list, requesting more myReels');
        add(GetMoreReelsEvent(event.filter, userId: event.userId));
      }
    } else {
      if (di<LayoutBloc>().state.currentIndex == 1) {
        Methods.printLog(
            'PageChangedEvent [13] - Handling General Reels (Explore Tab)');
        _pauseAndDisposeController(state.currentIndex, event.filter);
        await _initializeControllerForPage(event.newIndex);
        emit(state.copyWith(currentIndex: event.newIndex));
        Methods.printLog(
            'PageChangedEvent [14] - Updated currentIndex to ${event.newIndex}');

        if (event.newIndex == state.reelsList.length - 1 &&
            state.currentPagination < state.lastPage) {
          Methods.printLog(
              'PageChangedEvent [15] - Reached end of list, requesting more general reels');
          add(GetMoreReelsEvent(event.filter));
        }
      }
    }

    Methods.printLog('PageChangedEvent [16] - Finished handling page change');
  }
////

  Future<void> _playTappedReelEvent(
    PlayTappedReelEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.myReels) {
      PageController myReelsScrollCtrl = PageController(
        initialPage: event.index,
      );
      emit(state.copyWith(
          currentMyReelsIndex: event.index,
          myReelsScrollCtrl: myReelsScrollCtrl));
    }
  }

////
  Future<void> _onRefreshEvent(
    OnRefreshReelsEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      final updatedFollowingControllers =
          Map<int, VideoPlayerController>.from(state.followingVideoControllers);
      updatedFollowingControllers.forEach((key, controller) {
        controller.pause();
      });
      emit(state.copyWith(
        // followingReelsList: [],
        followingVideoControllers: const {}, // updatedFollowingControllers
      ));
    } else {
      final updatedControllers =
          Map<int, VideoPlayerController>.from(state.videoControllers);
      updatedControllers.forEach((key, controller) {
        controller.pause();
      });

      emit(state.copyWith(
        // reelsList: [],
        videoControllers: const {}, // updatedControllers,
      ));
    }

    if (event.filter == ReelsType.following) {
      add(const GetFollowingReelsEvent(onRefresh: true));
    } else {
      add(const GetReelsEvent(onRefresh: true));
    }
  }

///////////
  Future<void> _disposeControllersEvent(
    DisposeControllersEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    final updatedControllers =
        Map<int, VideoPlayerController>.from(state.videoControllers);
    updatedControllers.forEach((key, controller) {
      controller.dispose();
    });
    updatedControllers.clear(); // بعد الـ dispose إحذفهم

    final updatedFollowingControllers =
        Map<int, VideoPlayerController>.from(state.followingVideoControllers);
    updatedFollowingControllers.forEach((key, controller) {
      controller.dispose();
    });
    updatedFollowingControllers.clear();

    final updatedMyReelsControllers =
        Map<int, VideoPlayerController>.from(state.myReelsVideoControllers);
    updatedMyReelsControllers.forEach((key, controller) {
      controller.dispose();
    });
    updatedMyReelsControllers.clear();

    emit(state.copyWith(
      isDisposed: true,
      videoControllers: updatedControllers,
      followingVideoControllers: updatedFollowingControllers,
      myReelsVideoControllers: updatedMyReelsControllers,
    ));
  }

  // Future<void> _disposeControllersEvent(
  //   DisposeControllersEvent event,
  //   Emitter<GetReelsState> emit,
  // ) async {
  //   final updatedControllers =
  //       Map<int, VideoPlayerController>.from(state.videoControllers);
  //   updatedControllers.forEach((key, controller) {
  //     controller.dispose();
  //   });
  //   final updatedFollowingControllers =
  //       Map<int, VideoPlayerController>.from(state.followingVideoControllers);
  //   updatedFollowingControllers.forEach((key, controller) {
  //     controller.dispose();
  //   });
  //
  //   final updatedMyReelsControllers =
  //       Map<int, VideoPlayerController>.from(state.myReelsVideoControllers);
  //   updatedMyReelsControllers.forEach((key, controller) {
  //     controller.dispose();
  //   });
  //   emit(state.copyWith(
  //       isDisposed: true,
  //       videoControllers: updatedControllers,
  //       followingVideoControllers: updatedFollowingControllers,
  //       myReelsVideoControllers: updatedMyReelsControllers));
  // }

  Future<void> _initializeControllersEvent(
    InitializeControllersEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    emit(state.copyWith(
      videoControllers: const {},
      isDisposed: false,
      followingVideoControllers: const {},
      myReelsVideoControllers: const {},
    ));
  }

  Future<void> _toggleLikeEvent(
    ToggleLikeEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      final updatedReels = List<ReelsEntity>.from(state.followingReelsList);
      updatedReels[event.index] = updatedReels[event.index].copyWith(
        isLiked: !updatedReels[event.index].isLiked!,
        likeCount: (updatedReels[event.index].isLiked ?? false)
            ? (updatedReels[event.index].likeCount! - 1)
            : (updatedReels[event.index].likeCount! + 1),
      );
      emit(state.copyWith(followingReelsList: updatedReels.toSet()));

      // to handle add the like locally in the same reel in the reels list
      final updatedOtherReels = List<ReelsEntity>.from(state.reelsList);
      ReelsEntity? anotherReel;
      for (var reel in updatedOtherReels) {
        if (updatedReels[event.index].id == reel.id) {
          anotherReel = reel;
          break;
        }
      }
      if (anotherReel != null) {
        final reelIndex = updatedOtherReels.indexOf(anotherReel);
        updatedOtherReels[reelIndex] = updatedOtherReels[reelIndex].copyWith(
          isLiked: !updatedOtherReels[reelIndex].isLiked!,
          likeCount: (updatedOtherReels[reelIndex].isLiked ?? false)
              ? (updatedOtherReels[reelIndex].likeCount! - 1)
              : (updatedOtherReels[reelIndex].likeCount! + 1),
        );
        emit(state.copyWith(reelsList: updatedOtherReels.toSet()));
      }
    } else if (event.filter == ReelsType.myReels) {
      final updatedReels = List<ReelsEntity>.from(state.myReelsList);
      updatedReels[event.index] = updatedReels[event.index].copyWith(
        isLiked: !updatedReels[event.index].isLiked!,
        likeCount: (updatedReels[event.index].isLiked ?? false)
            ? (updatedReels[event.index].likeCount! - 1)
            : (updatedReels[event.index].likeCount! + 1),
      );
      emit(state.copyWith(myReelsList: updatedReels.toSet()));

      // to handle add the like locally in the same reel in the reels list
      final updatedOtherReels = List<ReelsEntity>.from(state.reelsList);
      ReelsEntity? anotherReel;
      for (var reel in updatedOtherReels) {
        if (updatedReels[event.index].id == reel.id) {
          anotherReel = reel;
          break;
        }
      }
      if (anotherReel != null) {
        final reelIndex = updatedOtherReels.indexOf(anotherReel);
        updatedOtherReels[reelIndex] = updatedOtherReels[reelIndex].copyWith(
          isLiked: !updatedOtherReels[reelIndex].isLiked!,
          likeCount: (updatedOtherReels[reelIndex].isLiked ?? false)
              ? (updatedOtherReels[reelIndex].likeCount! - 1)
              : (updatedOtherReels[reelIndex].likeCount! + 1),
        );
        emit(state.copyWith(reelsList: updatedOtherReels.toSet()));
      }

      // to handle add the like locally in the same reel in the following reels list
      final updatedFollowingReels =
          List<ReelsEntity>.from(state.followingReelsList);
      ReelsEntity? anotherFollowingReel;
      for (var reel in updatedFollowingReels) {
        if (updatedReels[event.index].id == reel.id) {
          anotherFollowingReel = reel;
          break;
        }
      }
      if (anotherFollowingReel != null) {
        final reelIndex = updatedFollowingReels.indexOf(anotherFollowingReel);
        updatedFollowingReels[reelIndex] =
            updatedFollowingReels[reelIndex].copyWith(
          isLiked: !updatedFollowingReels[reelIndex].isLiked!,
          likeCount: (updatedFollowingReels[reelIndex].isLiked ?? false)
              ? (updatedFollowingReels[reelIndex].likeCount! - 1)
              : (updatedFollowingReels[reelIndex].likeCount! + 1),
        );
        emit(state.copyWith(followingReelsList: updatedFollowingReels.toSet()));
      }
    } else {
      final updatedReels = List<ReelsEntity>.from(state.reelsList);
      updatedReels[event.index] = updatedReels[event.index].copyWith(
        isLiked: !updatedReels[event.index].isLiked!,
        likeCount: (updatedReels[event.index].isLiked ?? false)
            ? (updatedReels[event.index].likeCount! - 1)
            : (updatedReels[event.index].likeCount! + 1),
      );
      emit(state.copyWith(reelsList: updatedReels.toSet()));

      // to handle add the like locally in the same reel in the following reels list
      final updatedOtherReels =
          List<ReelsEntity>.from(state.followingReelsList);
      ReelsEntity? anotherReel;
      for (var reel in updatedOtherReels) {
        if (updatedReels[event.index].id == reel.id) {
          anotherReel = reel;
          break;
        }
      }
      if (anotherReel != null) {
        final reelIndex = updatedOtherReels.indexOf(anotherReel);
        updatedOtherReels[reelIndex] = updatedOtherReels[reelIndex].copyWith(
          isLiked: !updatedOtherReels[reelIndex].isLiked!,
          likeCount: (updatedOtherReels[reelIndex].isLiked ?? false)
              ? (updatedOtherReels[reelIndex].likeCount! - 1)
              : (updatedOtherReels[reelIndex].likeCount! + 1),
        );
        emit(state.copyWith(followingReelsList: updatedOtherReels.toSet()));
      }
    }
  }

  // Future<void> _toggleFollowEvent(
  //   ToggleFollowEvent event,
  //   Emitter<GetReelsState> emit,
  // ) async {
  //   final updatedReels = List<ReelsEntity>.from(state.reelsList);
  //   updatedReels[event.index].user = updatedReels[event.index].user?.copyWith(
  //         isFollow: !updatedReels[event.index].user!.isFollow!,
  //       );
  //   emit(state.copyWith(reelsList: updatedReels));
  // }

  Future<void> _toggleFollowEvent(
    ToggleFollowEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      final updatedReels = state.followingReelsList.map((reel) {
        if (reel.user?.id ==
            state.followingReelsList.toList()[event.index].user?.id) {
          return reel.copyWith(
            user: reel.user?.copyWith(
              isFollow: !reel.user!.isFollow!,
            ),
          );
        }
        return reel;
      }).toList();

      emit(state.copyWith(followingReelsList: updatedReels.toSet()));
    } else if (event.filter == ReelsType.myReels) {
      final updatedReels = state.myReelsList.map((reel) {
        if (reel.user?.id == state.myReelsList.toList()[event.index].user?.id) {
          return reel.copyWith(
            user: reel.user?.copyWith(
              isFollow: !reel.user!.isFollow!,
            ),
          );
        }
        return reel;
      }).toList();

      emit(state.copyWith(myReelsList: updatedReels.toSet()));
    } else {
      final updatedReels = state.reelsList.map((reel) {
        if (reel.user?.id == state.reelsList.toList()[event.index].user?.id) {
          return reel.copyWith(
            user: reel.user?.copyWith(
              isFollow: !reel.user!.isFollow!,
            ),
          );
        }
        return reel;
      }).toList();

      emit(state.copyWith(reelsList: updatedReels.toSet()));
    }
  }

  Future<void> _animateLikeEvent(
    AnimateLikeEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      final updatedReels = List<ReelsEntity>.from(state.followingReelsList);
      if (updatedReels[event.index].isLiked == false) {
        updatedReels[event.index] = updatedReels[event.index].copyWith(
          isLiked: true,
          likeCount: (updatedReels[event.index].likeCount! + 1),
        );
        emit(state.copyWith(followingReelsList: updatedReels.toSet()));

        // to handle add the like locally in the same reel in the reels list
        final updatedOtherReels = List<ReelsEntity>.from(state.reelsList);
        ReelsEntity? anotherReel;
        for (var reel in updatedOtherReels) {
          if (updatedReels[event.index].id == reel.id) {
            anotherReel = reel;
            break;
          }
        }
        if (anotherReel != null) {
          if (anotherReel.isLiked == false) {
            final reelIndex = updatedOtherReels.indexOf(anotherReel);
            updatedOtherReels[reelIndex] =
                updatedOtherReels[reelIndex].copyWith(
              isLiked: true,
              likeCount: (updatedOtherReels[reelIndex].likeCount! + 1),
            );
            emit(state.copyWith(reelsList: updatedOtherReels.toSet()));
          }
        }
      }
    } else if (event.filter == ReelsType.myReels) {
      final updatedReels = List<ReelsEntity>.from(state.myReelsList);
      if (updatedReels[event.index].isLiked == false) {
        updatedReels[event.index] = updatedReels[event.index].copyWith(
          isLiked: true,
          likeCount: (updatedReels[event.index].likeCount! + 1),
        );
        emit(state.copyWith(myReelsList: updatedReels.toSet()));

        // to handle add the like locally in the same reel in the reels list
        final updatedOtherReels = List<ReelsEntity>.from(state.reelsList);
        ReelsEntity? anotherReel;
        for (var reel in updatedOtherReels) {
          if (updatedReels[event.index].id == reel.id) {
            anotherReel = reel;
            break;
          }
        }
        if (anotherReel != null) {
          if (anotherReel.isLiked == false) {
            final reelIndex = updatedOtherReels.indexOf(anotherReel);
            updatedOtherReels[reelIndex] =
                updatedOtherReels[reelIndex].copyWith(
              isLiked: true,
              likeCount: (updatedOtherReels[reelIndex].likeCount! + 1),
            );
            emit(state.copyWith(reelsList: updatedOtherReels.toSet()));
          }
        }

        // to handle add the like locally in the same reel in the following reels list
        final updatedFollowingReels =
            List<ReelsEntity>.from(state.followingReelsList);
        ReelsEntity? anotherFollowingReel;
        for (var reel in updatedFollowingReels) {
          if (updatedReels[event.index].id == reel.id) {
            anotherFollowingReel = reel;
            break;
          }
        }
        if (anotherFollowingReel != null) {
          if (anotherFollowingReel.isLiked == false) {
            final reelIndex =
                updatedFollowingReels.indexOf(anotherFollowingReel);
            updatedFollowingReels[reelIndex] =
                updatedFollowingReels[reelIndex].copyWith(
              isLiked: true,
              likeCount: (updatedFollowingReels[reelIndex].likeCount! + 1),
            );
            emit(state.copyWith(
                followingReelsList: updatedFollowingReels.toSet()));
          }
        }
      }
    } else {
      final updatedReels = List<ReelsEntity>.from(state.reelsList);
      if (updatedReels[event.index].isLiked == false) {
        updatedReels[event.index] = updatedReels[event.index].copyWith(
          isLiked: true,
          likeCount: (updatedReels[event.index].likeCount! + 1),
        );
        emit(state.copyWith(reelsList: updatedReels.toSet()));

        // to handle add the like locally in the same reel in the following reels list
        final updatedOtherReels =
            List<ReelsEntity>.from(state.followingReelsList);
        ReelsEntity? anotherReel;
        for (var reel in updatedOtherReels) {
          if (updatedReels[event.index].id == reel.id) {
            anotherReel = reel;
            break;
          }
        }
        if (anotherReel != null) {
          if (anotherReel.isLiked == false) {
            final reelIndex = updatedOtherReels.indexOf(anotherReel);
            updatedOtherReels[reelIndex] =
                updatedOtherReels[reelIndex].copyWith(
              isLiked: true,
              likeCount: (updatedOtherReels[reelIndex].likeCount! + 1),
            );
            emit(state.copyWith(followingReelsList: updatedOtherReels.toSet()));
          }
        }
      }
    }

    emit(state.copyWith(likeHeight: 100.0, likeWidth: 100.0));
    await Future.delayed(const Duration(milliseconds: 110));
    emit(state.copyWith(likeHeight: 60.0, likeWidth: 60.0));
    await Future.delayed(const Duration(milliseconds: 500));
    emit(state.copyWith(likeHeight: 0.0, likeWidth: 0.0));
  }

  Future<void> _seekVideoEvent(
    SeekVideoEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    if (event.filter == ReelsType.following) {
      final controller =
          state.followingVideoControllers[state.currentFollowingIndex];
      if (controller != null) {
        controller.seekTo(event.position);
        emit(state.copyWith(
            followingVideoPosition: event.position, isSeeking: true));
      }
    } else if (event.filter == ReelsType.myReels) {
      final controller =
          state.myReelsVideoControllers[state.currentMyReelsIndex];
      if (controller != null) {
        controller.seekTo(event.position);
        emit(state.copyWith(
            myReelsVideoPosition: event.position, isSeeking: true));
      }
    } else {
      final controller = state.videoControllers[state.currentIndex];
      if (controller != null) {
        controller.seekTo(event.position);
        emit(state.copyWith(videoPosition: event.position, isSeeking: true));
      }
    }
  }

  // my reels
  Future<void> _editReelDescription(
    UpdateReelEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    emit(state.copyWith(updateReelsState: RequestState.loading));

    final result = await updateReelDescriptionUseCase(
        ReelParam(reelId: event.reelId, description: event.description));

    result.fold(
      (left) => emit(state.copyWith(
        updateReelsState: handleErrorResponse(left),
        myReelMessage: NetworkExceptions.getErrorMessage(left),
      )),
      (right) {
        final updatedReels = List<ReelsEntity>.from(state.myReelsList);
        updatedReels[event.index] = updatedReels[event.index].copyWith(
          description: event.description,
        );
        emit(state.copyWith(
          myReelsList: updatedReels.toSet(),
          updateReelsState: handleLoadedResponse(right.data),
          myReelMessage: right.message,
        ));

        emit(state.copyWith(
          updateReelsState: RequestState.idle,
        ));
      },
    );
  }

  void _listenerMyReelsWithoutController(
    AddListenerMyReelsWithoutControllerEvent event,
    Emitter<GetReelsState> emit,
  ) {
    if (state.currentMyReelsPagination < state.lastMyReelsPage) {
      final int currentPage = state.currentMyReelsPagination + 1;
      emit(state.copyWith(currentMyReelsPagination: currentPage));
      add(GetMyReels(isLoading: false, userId: event.userID));
    }
  }

  Future<void> _deleteReel(
    DeleteReelEvent event,
    Emitter<GetReelsState> emit,
  ) async {
    emit(state.copyWith(deleteReelsState: RequestState.loading));
    final result = await deleteReelUseCase(ReelParam(
      reelId: event.reelId,
    ));

    result.fold(
      (left) => emit(state.copyWith(
        deleteReelsState: handleErrorResponse(left),
        myReelMessage: NetworkExceptions.getErrorMessage(left),
      )),
      (right) {
        final updatedReels = List<ReelsEntity>.from(state.myReelsList);
        updatedReels.removeAt(event.index);

        state.myReelsVideoControllers[event.index]?.pause();
        state.myReelsVideoControllers[event.index]?.dispose();
        final updatedControllers =
            Map<int, VideoPlayerController>.from(state.myReelsVideoControllers);
        updatedControllers.remove(event.index);

        emit(state.copyWith(
            myReelsList: updatedReels.toSet(),
            deleteReelsState: handleLoadedResponse(right.data),
            myReelMessage: right.message,
            myReelsVideoControllers: updatedControllers));

        emit(state.copyWith(
          deleteReelsState: RequestState.idle,
        ));
      },
    );
  }

  Future<void> _getMyReelsEvent(
    GetMyReels event,
    Emitter<GetReelsState> emit,
  ) async {
    final AssetCacheManager assetCacheManager = AssetCacheManager();

    if (state.requestMyReelsState == RequestState.loading) return;

    if (event.isLoading == true) {
      emit(state.copyWith(requestMyReelsState: RequestState.loading));
    }
    final result = await myReelsUseCase(
        ReelParam(userId: event.userId, page: state.currentMyReelsPagination));

    result.fold((failure) {
      emit(state.copyWith(
        myReelMessage: NetworkExceptions.getErrorMessage(failure),
        requestMyReelsState: handleErrorResponse(failure),
      ));
    }, (success) {
      final newReels = success.data ?? [];
      final updatedReelsList = List.of(state.myReelsList)..addAll(newReels);
      for (final element in updatedReelsList) {
        if (element.url != null && element.url?.isNotEmpty == true) {
          DefaultCacheManager().getSingleFile(element.url ?? "");
        }
        if (element.subFrame != null && element.subFrame?.isNotEmpty == true) {
          assetCacheManager.getCachedAsset(element.subFrame ?? "");
        }
      }
      emit(state.copyWith(
        myReelsList: handlePaginationResponse<ReelsEntity>(
          result: success.data,
          currentList: state.myReelsList.toList(),
          currentPage: state.currentMyReelsPagination,
        ).toSet(),
        lastMyReelsPage: success.paginates?.lastPage ?? 1,
        requestMyReelsState:
            handleLoadedResponse<List<ReelsEntity>>(success.data),
      ));
    });
  }

  void _addEventListener(
    AddListenerEvent event,
    Emitter<GetReelsState> emit,
  ) {
    final scrollCtrl = state.myReelsGrideViewScrollController
      ..addListener(() => _listenerReels(event.userId));
    emit(state.copyWith(myReelsGrideViewScrollController: scrollCtrl));
  }

  void _removeEventListener(
    RemoveListenerEvent event,
    Emitter<GetReelsState> emit,
  ) {
    final scrollCtrl = state.myReelsGrideViewScrollController
      ..removeListener(() => _listenerReels(event.userId));
    emit(state.copyWith(myReelsGrideViewScrollController: scrollCtrl));
  }

  void _listenerReels(String userId) {
    handleScrollListener(
      controller: state.myReelsGrideViewScrollController,
      currentPage: state.currentMyReelsPagination,
      lastPage: state.lastMyReelsPage,
      fun: () {
        final int currentPage = state.currentMyReelsPagination + 1;
        emit(state.copyWith(currentMyReelsPagination: currentPage));
        add(GetMyReels(isLoading: false, userId: userId));
      },
    );
  }
}
