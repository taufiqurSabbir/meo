part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/first_card_body.dart';

class MyReelsView extends StatefulWidget {
  final List<ReelsEntity> myReelsList;
  final GetReelsBloc getReelsBloc;

  final String userId;
  final List<VideoPlayerController> controllers;
  final bool isMyProfile;

  const MyReelsView(
      {super.key,
      required this.getReelsBloc,
      required this.myReelsList,
      required this.isMyProfile,
      required this.controllers,
      required this.userId});

  @override
  MyReelsViewState createState() => MyReelsViewState();
}

class MyReelsViewState extends State<MyReelsView> {
  @override
  void initState() {
    super.initState();
    widget.getReelsBloc.add(AddListenerEvent(userId: widget.userId));
  }

  @override
  void dispose() {
    widget.getReelsBloc.add(RemoveListenerEvent(userId: widget.userId));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetReelsBloc, GetReelsState>(
      bloc: widget.getReelsBloc,
      builder: (context, state) {
        return HandlingDataWidget(
          reqState: state.requestMyReelsState,
          title: StringManager.noReals,
          subTitle: StringManager.noRealsSubTitle,
          onTap: () {
            widget.getReelsBloc.add(GetMyReels(userId: widget.userId));
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              if (scrollNotification is ScrollEndNotification) {
                final metrics = scrollNotification.metrics;
                if (metrics.pixels == metrics.maxScrollExtent) {
                  widget.getReelsBloc
                      .add(AddListenerMyReelsWithoutControllerEvent(
                    userID: widget.userId,
                  ));
                }
              }
              return false;
            },
            child: GridView(
              padding: context.paddingAll(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.8,
                crossAxisSpacing: 1,
                mainAxisSpacing: 1,
              ),
              children: state.myReelsList.toList().asMap().entries.map((entry) {
                final index = entry.key;
                // Methods.printLog("frame =====> ${state.myReelsList[index].subFrame}");
                return GestureDetector(
                  onTap: () {
                    widget.getReelsBloc.add(PlayTappedReelEvent(
                      index,
                      ReelsType.myReels,
                    ));
                    Navigator.pushNamed(
                      context,
                      Routes.myReelsView,
                      arguments: PlayMyReelParam(
                        index: index,
                        userId: widget.userId,
                        reelViewerBloc:
                            di<ReelViewerBloc>(instanceName: 'registerFactory'),
                        getReelsBloc: widget.getReelsBloc,
                      ),
                    );
                  },
                  onLongPress: () {},
                  child: Stack(
                    children: [
                      state.myReelsList.toList()[index].subFrame == null ||
                              state.myReelsList.toList()[index].subFrame == ''
                          ? Positioned.fill(
                              child: Image.asset(
                                AssetsManager.reelPlaceholder,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Positioned.fill(
                              child: ImageViewWidget(
                                url: state.myReelsList
                                        .toList()[index]
                                        .subFrame ??
                                    '',
                                boxFit: BoxFit.cover,
                              ),
                            ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: Icon(CupertinoIcons.play_arrow,
                            color: ColorManager.white, size: 20.sp),
                      ),
                      if (widget.isMyProfile)
                        Positioned(
                          top: -5,
                          right: -5,
                          child: PopupMenuButton<int>(
                            icon: Icon(
                              Icons.more_vert,
                              size: 30.sp,
                              color: ColorManager.offWhite,
                            ),
                            onSelected: (value) => value == 1
                                ? _deleteReel(index)
                                : _editCaption(index),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 1,
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        AssetsManager.trashIcon,
                                        height: 20.w,
                                        width: 20.w,
                                        color: ColorManager.white,
                                      ),
                                      5.wBox,
                                      TextWidget(
                                        StringManager.delete.tr(),
                                        textAlign: TextAlign.center,
                                        style: context.bodyMedium
                                            .colorExt(ColorManager.whiteColor),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              PopupMenuItem(
                                value: 2,
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        AssetsManager.editMyProfile,
                                        height: 20.w,
                                        width: 20.w,
                                        color: ColorManager.white,
                                      ),
                                      5.wBox,
                                      TextWidget(
                                        StringManager.edit.tr(),
                                        textAlign: TextAlign.center,
                                        style: context.bodyMedium
                                            .colorExt(ColorManager.whiteColor),
                                      ),
                                      20.wBox,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            offset: const Offset(50, 30),
                            shape: RoundedRectangleBorder(
                              borderRadius: 6.radius,
                            ),
                            color: ColorManager.black.withValues(alpha: (0.69)),
                            elevation: 2,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
              // itemCount: state.myReelsList.length,
              // controller: state.myReelsGrideViewScrollController,
              // itemBuilder: (context, index) {
              //   return;
              // },
            ),
          ),
        );
      },
    );
  }

  void _deleteReel(int index) {
    widget.getReelsBloc
        .add(DeleteReelEvent(index, widget.myReelsList[index].id.toString()));
  }

  void _editCaption(int index) {
    TextEditingController captionController =
        TextEditingController(text: widget.myReelsList[index].description);
    showDialog(
        context: context,
        builder: (_) => AnimatedDialog(
              title: StringManager.editReelDesc.tr(),
              titleDivider: false,
              onTapCancel: () {
                Navigator.pop(context);
              },
              onTap: () {
                widget.getReelsBloc.add(UpdateReelEvent(
                    index,
                    captionController.text,
                    widget.myReelsList[index].id.toString()));
                Navigator.pop(context);
              },
              conText: StringManager.save,
              child: TextInputWidget(
                '',
                maxLines: 2,
                minLines: 1,
                contentPadding: EdgeInsets.zero,
                border: const UnderlineInputBorder(),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: ColorManager.primary, width: 1),
                ),
                errorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: ColorManager.primary, width: 1),
                ),
                focusedErrorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: ColorManager.primary, width: 1),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: ColorManager.primary, width: 1),
                ),
                controller: captionController,
                validator: (value) {
                  return null;
                },
                hintStyle: context.bodyMedium.w400.colorExt(
                  ColorManager.greyTextColor,
                ),
                textColor: ColorManager.blackColor,
                fillColor: ColorManager.white,
              ),
            ));
  }
}
