part of 'package:general/src/features/home/presentation/home/view/home_page.dart';

class _LiveViewBody extends StatefulWidget {
  const _LiveViewBody({required this.bloc});

  final HomeBloc bloc;

  @override
  State<_LiveViewBody> createState() => _LiveViewBodyState();
}

class _LiveViewBodyState extends State<_LiveViewBody> {
  bool engineCreated = false;

  @override
  void initState() {
    if (!widget.bloc.state.reqStateLive.isLoaded) {
      widget.bloc.add(const FetchLiveRoomsEvent());
    } else {
      widget.bloc.add(const FetchLiveRoomsEvent(isFirstPage: false));
    }
    if (!di<GetCarouselBloc>().state.liveState.isLoaded) {
      di<GetCarouselBloc>().add(const GetLiveCarouselEvent());
    }
    widget.bloc.add(const LiveAddListenerEvent());

    if (!LayoutPage.isKeepInRoom.value && MainController.isAutoPreview) {
      ZegoExpressEngine.createEngineWithProfile(ZegoEngineProfile(
        appID,
        ZegoScenario.Broadcast,
        appSign: appSign,
        enablePlatformView: false,
      )).then((v) {
        engineCreated = true;
        ZegoExpressEngine.instance.loginRoom(
          MyDataModel.getInstance().id!.toString(),
          ZegoUser(
            MyDataModel.getInstance().id!.toString(),
            MyDataModel.getInstance().name ?? '',
          ),
        );
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    widget.bloc.add(const LiveRemoveListenerEvent());
    if (!LayoutPage.isKeepInRoom.value &&
        MainController.isAutoPreview &&
        engineCreated) {
      ZegoExpressEngine.instance
          .logoutRoom(MyDataModel.getInstance().id!.toString())
          .onError((e, x) {
        return ZegoRoomLogoutResult(1, {});
      });
    }
    engineCreated = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicatorWidget(
      onRefresh: () async {
        di<GetCarouselBloc>().add(const GetLiveCarouselEvent(isLoading: false));
        widget.bloc.add(const FetchLiveRoomsEvent(
          isFirstPage: true,
        ));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: widget.bloc.state.liveScrollCtrl,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: context.paddingSymmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CarouselWidget(
                    type: "event",
                    source: 'live',
                  ),
                  10.hBox,
                  GridView.builder(
                    itemCount: widget.bloc.state.live.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: context.paddingOnly(bottom: 70),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10.h,
                      crossAxisSpacing: 10.w,
                      childAspectRatio: 0.8,
                    ),
                    itemBuilder: (context, index) {
                      final room = widget.bloc.state.live[index];
                      return LiveStreamPreviewCard(
                        key: ValueKey('live_${room.id}'),
                        room: room,
                        onTap: () async {
                          ZegoExpressEngine.instance
                              .logoutRoom(
                                  MyDataModel.getInstance().id?.toString())
                              .then((_) async {
                            if (room.isLive ?? false) {
                              await ZegoExpressEngine.instance.stopPreview();
                              await ZegoExpressEngine.destroyEngine();
                              engineCreated = false;
                              Methods().checkIfRoomHasPassword(
                                context: context,
                                roomData: room,
                                isFomHome: true,
                                isLive: true,
                              );
                            } else {
                              Navigator.pushNamed(
                                context,
                                Routes.endedLiveScreen,
                                arguments: room,
                              );
                            }
                          }).onError((_, __) {
                            if (room.isLive ?? false) {
                              engineCreated = false;
                              Methods().checkIfRoomHasPassword(
                                context: context,
                                roomData: room,
                                isFomHome: true,
                                isLive: true,
                              );
                            } else {
                              Navigator.pushNamed(
                                context,
                                Routes.endedLiveScreen,
                                arguments: room,
                              );
                            }
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// New Widget for Live Stream Preview with Visibility Detection
class LiveStreamPreviewCard extends StatefulWidget {
  const LiveStreamPreviewCard({
    super.key,
    required this.room,
    required this.onTap,
  });

  final RoomEntity room;
  final VoidCallback onTap;

  @override
  State<LiveStreamPreviewCard> createState() => _LiveStreamPreviewCardState();
}

class _LiveStreamPreviewCardState extends State<LiveStreamPreviewCard> {
  Widget? _previewWidget;
  int? _viewID;
  bool _isPlaying = false;
  bool getFrame = false;
  ValueNotifier<bool> isCameraOn = ValueNotifier<bool>(true);

  final GlobalKey _visibilityKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (!LayoutPage.isKeepInRoom.value && MainController.isAutoPreview) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!LayoutPage.isKeepInRoom.value && MainController.isAutoPreview) {
            _startPlaying();
            _setupCameraStateListener();
          }
        });
      });
    }
  }

  void _setupCameraStateListener() {
    // Listen to remote camera state changes
    ZegoExpressEngine.onRemoteCameraStateUpdate = (remoteUserId, status) {
      log('Remote camera state update: $remoteUserId, $status');
      int userID = int.parse(remoteUserId.split('_')[1]);
      if (userID.toString() == widget.room.ownerId.toString()) {
        if (status == ZegoRemoteDeviceState.Mute ||
            status == ZegoRemoteDeviceState.Disable) {
          isCameraOn.value = false;
        } else if (status == ZegoRemoteDeviceState.Open) {
          isCameraOn.value = true;
        }
        isCameraOn.notifyListeners();
      }
    };
    ZegoExpressEngine.onPlayerRenderCameraVideoFirstFrame = (streamId) {
      getFrame = true;
      isCameraOn.notifyListeners();
    };
  }

  Future<void> _startPlaying() async {
    if (_isPlaying || !(widget.room.isLive ?? false)) return;

    try {
      final streamId =
          '${widget.room.id!.toString()}_${widget.room.ownerId}_call';

      // Create canvas view widget
      final canvasWidget =
          await ZegoExpressEngine.instance.createCanvasView((viewID) {
        _viewID = viewID;

        // Start playing the stream with the canvas
        var playerConfig = ZegoPlayerConfig.defaultConfig();
        if (ZegoController.liveType == "L3") {
          playerConfig.resourceMode = ZegoStreamResourceMode.OnlyL3;
        } else if (ZegoController.liveType == "CDN") {
          playerConfig.resourceMode = ZegoStreamResourceMode.OnlyCDN;
        } else {
          playerConfig.resourceMode = ZegoStreamResourceMode.OnlyRTC;
        }
        ZegoExpressEngine.instance.startPlayingStream(
          streamId,
          canvas: ZegoCanvas(
            viewID,
            viewMode: ZegoViewMode.AspectFill,
          ),
          config: playerConfig,
        );

        // Mute the stream audio
        ZegoExpressEngine.instance.mutePlayStreamAudio(streamId, true);
      });

      if (mounted) {
        setState(() {
          _previewWidget = canvasWidget;
          _isPlaying = true;
        });
        isCameraOn.notifyListeners();
      }
    } catch (e) {
      _isPlaying = false;
      isCameraOn.notifyListeners();
      log('Error starting preview: $e');
    }
  }

  void _stopPlaying() {
    if (!_isPlaying) return;
    try {
      final streamId =
          '${widget.room.id!.toString()}_${widget.room.ownerId}_call';

      ZegoExpressEngine.instance.stopPlayingStream(streamId);

      if (_viewID != null) {
        ZegoExpressEngine.instance.destroyCanvasView(_viewID!);
        _viewID = null;
      }

      if (mounted) {
        setState(() {
          _previewWidget = null;
          _isPlaying = false;
        });
      } else {
        _previewWidget = null;
        _isPlaying = false;
      }
      isCameraOn.notifyListeners();
    } catch (e) {
      _isPlaying = false;
      isCameraOn.notifyListeners();
      log('Error stopping preview: $e');
    }
  }

  @override
  void dispose() {
    if (!LayoutPage.isKeepInRoom.value && MainController.isAutoPreview) {
      _stopPlaying();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: (info) {
        // If visibility is less than 20%, stop playing
        if (info.visibleFraction < 0.8 && _isPlaying) {
          if (!LayoutPage.isKeepInRoom.value && MainController.isAutoPreview) {
            _stopPlaying();
          }
        }
        // If visibility is more than 50%, start playing
        else if (info.visibleFraction > 0.8 && !_isPlaying) {
          if (!LayoutPage.isKeepInRoom.value && MainController.isAutoPreview) {
            _startPlaying();
          }
        }
      },
      child: MultiTapCard(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: 8.radius,
          child: Stack(
            alignment: AlignmentDirectional.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // Live stream preview or fallback image
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: isCameraOn,
                  builder: (context, value, child) {
                    return _buildPreviewContent();
                  },
                ),
              ),
              // Gradient overlay with info
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: ScreenUtil().screenWidth,
                  height: 55.h,
                  padding: context.paddingSymmetric(horizontal: 7.5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.5),
                        Colors.transparent
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: SizedBox.shrink(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 160.w),
                            child: Text(
                              widget.room.ownerName ?? '',
                              style: context.bodyMedium.colorExt(Colors.white),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          1.hBox,
                          Row(
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 120.w),
                                child: Text(
                                  widget.room.roomIntro ?? '',
                                  style: context.bodySmall
                                      .colorExt(Colors.white.withOpacity(0.6)),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              const Spacer(),
                              VisitorsCount(
                                count:
                                    (widget.room.visitorsCount ?? 0).toString(),
                                iconSize: 15.w,
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (_previewWidget != null && isCameraOn.value && _isPlaying && getFrame) {
      // Show live preview when camera is on
      return _previewWidget!;
    } else {
      // Fallback to static image
      return ImageViewWidget(
        url: widget.room.cover ?? widget.room.ownerImage ?? "",
        boxFit: BoxFit.cover,
      );
    }
  }
}
