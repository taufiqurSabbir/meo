import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/component/buttons/emojie/emojie_controller.dart';
import 'package:general/src/features/room/presentation/manager/emojie_manager/emojie_bloc.dart';
import 'package:general/src/features/room/presentation/manager/emojie_manager/emojie_event.dart';
import 'package:general/src/features/room/presentation/manager/emojie_manager/emojie_state.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

import '../../../../data/model/emoji_model.dart';

class EmojiePageView extends StatefulWidget {
  final String userId;
  final String roomId;

  const EmojiePageView({
    required this.numberOfPages,
    required this.roomId,
    required this.userId,
    super.key,
  });

  final int numberOfPages;

  @override
  State<EmojiePageView> createState() => _EmojiePageViewState();
}

class _EmojiePageViewState extends State<EmojiePageView> {
  final ValueNotifier<int> _pageIndexNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    if (di<EmojieBloc>().state is! GetEmojieSucssesState) {
      di<EmojieBloc>().add(GetEmojieEvent());
    }
    super.initState();
  }

  @override
  void dispose() {
    _pageIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EmojieBloc, EmojieStates>(
      bloc: di<EmojieBloc>(),
      builder: (context, state) {
        if (state is GetEmojieErrorState) {
          return Center(
            child: ErrorView(
              onTap: () => di<EmojieBloc>().add(GetEmojieEvent()),
            ),
          );
        } else if (state is GetEmojieLoadingState) {
          return const Center(child: LoadingView());
        } else if (state is GetEmojieSucssesState) {
          int emojisPerPage = 15;

          List<List<EmojiModel>> emojiPages = [];
          for (int i = 0; i < state.data.length; i += emojisPerPage) {
            int end = i + emojisPerPage;
            if (end > state.data.length) {
              end = state.data.length;
            }
            emojiPages.add(state.data.sublist(i, end));
          }

          return Column(
            children: [
              SizedBox(
                height: 250.h,
                child: PageView.builder(
                  itemCount: emojiPages.length,
                  onPageChanged: (value) => _pageIndexNotifier.value = value,
                  itemBuilder: (context, pageIndex) {
                    return GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        crossAxisSpacing: 10.0,
                        mainAxisSpacing: 10.0,
                      ),
                      padding: context.paddingAll(0),
                      itemCount: emojiPages[pageIndex].length,
                      itemBuilder: (context, index) {
                        final emoji = emojiPages[pageIndex][index];

                        return InkWell(
                          onTap: () {
                            Navigator.pop(context);

                            if (MainController.streamType.value == "audio") {
                              EmojieController().showingEmojie(
                                  userId: widget.userId,
                                  emojieData: EmojieData(
                                    emojie: emoji.emoji,
                                    emojieId: emoji.id,
                                    length: emoji.tLength,
                                  ),
                                  timeEmojie: emoji.tLength);

                              ZegoUIKit.instance.sendInRoomCommand(
                                  getMessagaRealTime(emoji.id, emoji.emoji,
                                      emoji.tLength, widget.userId),
                                  []);
                            } else {
                              MainController().sendMessage(
                                  MainController.sendEmojieKey + emoji.emoji,
                                  'message');
                            }
                          },
                          child: Padding(
                            padding: EdgeInsets.all(10.r),
                            child: Methods().isSvgaFile(emoji.emoji)
                                ? CacheSvgaWidget(
                                    url: EndPoints.getImage(emoji.emoji),
                                  )
                                : ImageViewWidget(
                                    url: EndPoints.getImage(emoji.emoji),
                                    boxFit: BoxFit.contain,
                                  ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              ValueListenableBuilder<int>(
                valueListenable: _pageIndexNotifier,
                builder: (context, currentPage, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(emojiPages.length, (index) {
                      return Container(
                        margin: context.paddingSymmetric(horizontal: 4.0),
                        width: 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              currentPage == index ? Colors.white : Colors.grey,
                        ),
                      );
                    }),
                  );
                },
              )
            ],
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }

  String getMessagaRealTime(
      int idEmojie, String emojie, int lenght, String userId) {
    var mapInformation = {
      "messageContent": {
        "message": "showEmojie",
        "id": idEmojie,
        "emoji": emojie,
        "t_length": lenght,
        "id_user": userId
      }
    };
    String map = jsonEncode(mapInformation);
    return map;
  }
}
