import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/vip_container.dart';
import 'package:general/src/features/room/data/model/bubble_padding.dart';
import 'package:general/src/features/room/presentation/component/games/free_games/dice_game_body.dart';
import 'package:general/src/features/room/presentation/component/games/free_games/lucky_number_game_body.dart';
import 'package:general/src/features/room/presentation/component/games/free_games/rps_game_body.dart';
import 'package:general/src/features/room/presentation/component/messages/lucky_box_view.dart';
import 'package:general/src/features/room/presentation/component/messages/lucky_box_winner_view.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/message/input_board.dart';

class MessagesView extends StatefulWidget {
  final ZegoInRoomMessage? message;
  final MyDataModel? userModel;
  final EnterRoomModel? room;

  const MessagesView({
    super.key,
    required this.message,
    required this.userModel,
    required this.room,
  });

  @override
  State<MessagesView> createState() => _MessagesViewState();
}

class _MessagesViewState extends State<MessagesView> {
  static final Map<int, BubblePadding?> _bubbleCache = {};

  BubblePadding? findBubblePaddingById(int bubbleId) {
    if (_bubbleCache.containsKey(bubbleId)) {
      return _bubbleCache[bubbleId];
    }

    final cachedJson = HiveManager().getData<String>(
      KeysManager.BUBBLE_PADDING_BOX,
      KeysManager.BUBBLE_PADDING_KEY,
    );

    final parsedMap = _parseBubbleMapFromJson(cachedJson);

    if (parsedMap.containsKey(bubbleId)) {
      _bubbleCache[bubbleId] = parsedMap[bubbleId];
      return parsedMap[bubbleId];
    }

    return null;
  }

  List<BubblePadding>? _parseBubbleListFromJson(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded
          .map((element) =>
              BubblePadding.fromJson(element as Map<String, dynamic>))
          .toList();
    } catch (error) {
      Methods.printLog('❌ Failed to decode cache: $error');
      return null;
    }
  }

  Map<int, BubblePadding> _parseBubbleMapFromJson(String? jsonString) {
    final list = _parseBubbleListFromJson(jsonString);
    if (list == null) return {};
    return {for (final element in list) element.id: element};
  }

  String filterArabicBadWords(String message, List<String> arabicBadWords) {
    for (final badWord in arabicBadWords) {
      final regex = RegExp(
        r'(?<!\w)' + RegExp.escape(badWord) + r'(?!\w)',
        caseSensitive: false,
      );
      message = message.replaceAll(regex, '****');
    }
    return message;
  }

  @override
  Widget build(BuildContext context) {
    return _buildCommentBody(
      context,
      widget.message?.attributes ?? {},
      Methods.safeHexColor(widget.message?.attributes["c"] ?? "") ??
          ColorManager.white,
      padding: findBubblePaddingById(
              int.parse(widget.message?.attributes["buId"] ?? "-1"))
          ?.edgeInsets,
    );
  }

  Map<String, dynamic> extractGiftInfo(String text) {
    final normalizedText = text.trim();

    final patterns = [
      {
        'regex': RegExp(
            r'^(\d+)\s*x\s*ارسل هدية\s*قيمتها\s*(\d+)\s*الى\s*(.+)$',
            caseSensitive: false),
        'lang': 'ar',
      },
      {
        'regex': RegExp(
            r'^(\d+)\s*x\s*Send a gift\s*its value\s*(\d+)\s*to\s*(.+)$',
            caseSensitive: false),
        'lang': 'en',
      },
    ];

    for (final pattern in patterns) {
      final match = (pattern['regex'] as RegExp).firstMatch(normalizedText);
      if (match != null) {
        return {
          'count': int.parse(match.group(1)?.trim() ?? "0"),
          'price': int.parse(match.group(2)?.trim() ?? "0"),
          'name': match.group(3)?.trim(),
          'lang': pattern['lang'],
        };
      }
    }

    return {};
  }

  String formatMessage(ZegoInRoomMessage? message) {
    final rawMessage = message?.message;
    if (rawMessage == null || rawMessage.isEmpty) return '';

    if (rawMessage.contains('BeAdMiN')) {
      final lang = Methods.getLang();
      if (lang == 'en') {
        return rawMessage.replaceAll('BeAdMiN', 'set as administrator');
      } else if (lang == 'ar') {
        return rawMessage.replaceAll('BeAdMiN', ' اصبح مشرفا ');
      } else if (lang == 'tr') {
        return rawMessage.replaceAll('BeAdMiN', 'Bir süpervizör ol');
      } else if (lang == 'ur') {
        return rawMessage.replaceAll('BeAdMiN', 'سپروائزر بنیں۔');
      } else {
        return rawMessage.replaceAll('BeAdMiN', 'पर्यवेक्षक बनें');
      }
    }
    if (rawMessage.contains('removedFromAdmins')) {
      final lang = Methods.getLang();
      if (lang == 'en') {
        return rawMessage.replaceAll(
            'removedFromAdmins', 'removed as administrator');
      } else if (lang == 'ar') {
        return rawMessage.replaceAll(
            'removedFromAdmins', ' محذوف من المشرفين ');
      } else if (lang == 'tr') {
        return rawMessage.replaceAll(
            'removedFromAdmins', 'Yönetici olarak kaldırıldı');
      } else if (lang == 'ur') {
        return rawMessage.replaceAll(
            'removedFromAdmins', 'منتظم کے طور پر ہٹا دیا گیا');
      } else {
        return rawMessage.replaceAll(
            'removedFromAdmins', 'प्रशासक के रूप में हटाया गया');
      }
    }

    final arabicPattern = RegExp(r'ارسل هدية\s+قيمتها');
    final englishPattern = RegExp(r'Send a gift its value');

    if (arabicPattern.hasMatch(rawMessage) ||
        englishPattern.hasMatch(rawMessage)) {
      final giftData = extractGiftInfo(rawMessage);
      if (giftData.isEmpty) return rawMessage;

      final lang = Methods.getLang();
      if (lang == 'en') {
        return '${giftData['count']} x Send a gift its value ${giftData['price']} to ${giftData['name']}';
      } else if (lang == 'ar') {
        return '${giftData['count']} x ارسل هدية قيمتها ${giftData['price']} إلى ${giftData['name']}';
      } else if (lang == 'tr') {
        return '${giftData['count']} x ${giftData['name']} kişisine değeri ${giftData['price']} olan bir hediye gönder';
      } else if (lang == 'ur') {
        return '${giftData['count']} x ${giftData['name']} کو ${giftData['price']} مالیت کا تحفہ بھیجیں';
      } else {
        return '${giftData['count']} x ${giftData['name']} को ${giftData['price']} मूल्य का उपहार भेजें';
      }
    }
    return filterArabicBadWords(rawMessage, StringManager.arabicBadWords);
  }

  int estimateLineCountByFixedCharLine(String text) {
    const int charsPerLine = 20;
    final int totalChars = text.length;
    final int lines = (totalChars / charsPerLine).ceil();

    if (totalChars % charsPerLine == 0 && totalChars != 0) {
      return lines + 1;
    }
    if (lines <= 1) return 1;

    return lines;
  }

  Padding _buildCommentBody(
    BuildContext context,
    Map<String, dynamic> value,
    Color getNameColor, {
    EdgeInsets? padding,
  }) {
    return Padding(
      padding: context.paddingAll(5),
      child: widget.message?.message.contains("Entered the room") ?? false
          ? Container(
              padding: context.paddingAll(5),
              decoration: BoxDecoration(
                borderRadius: 4.radius,
                color: const Color(0xFFD9D9D9).withValues(alpha: (0.25)),
              ),
              child: Text.rich(
                _textStyle(
                  Methods.getLang() == 'ar'
                      ? "${widget.message?.user.name ?? ""} ${StringManager.enterTheRoom.tr()}"
                      : widget.message?.message ?? "",
                  mentionStyle: context.bodyMedium
                      .size(13)
                      .colorExt(ColorManager.primary),
                  defaultStyle: context.bodyMedium
                      .size(13)
                      .colorExt(ColorManager.whiteColor),
                ),
              ),
            )
          : widget.message?.message == StringManager.winInLuckyBoxMessageKey
              ? LuckyBoxWinnerView(
                  name: widget.message?.user.name ?? "",
                  coins: widget.message?.attributes['coins'] ?? "0",
                )
              : widget.message?.message == StringManager.sendBoxMessageKey
                  ? LuckyBoxView(
                      data: widget.message?.attributes ?? {},
                      name: widget.message?.user.name ?? "",
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onLongPress: () {
                            String name = (widget.message?.user.name ?? "")
                                .replaceAll(" ", "_");
                            Navigator.of(context).push(
                              ZegoLiveAudioRoomInRoomMessageInputBoard(
                                mention: "@$name",
                                innerText: ZegoInnerText(),
                              ),
                            );
                          },
                          child: UserImage(
                            image: value['img'] ?? "",
                            imageSize: 30.h,
                          ),
                        ),
                        7.5.wBox,
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GradientTextVip(
                                    width: 110.w,
                                    isVip: widget.message?.attributes["c"] !=
                                            null &&
                                        (widget.message?.attributes["c"] ?? '')
                                            .startsWith('#'),
                                    text: widget.message?.user.name ?? "",
                                    color: getNameColor,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    textAlign: TextAlign.center,
                                    textStyle: context.bodyMedium.w500
                                        .size(14)
                                        .colorExt(getNameColor),
                                  ),
                                  3.hBox,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      if (value["v"] != "")
                                        VipContainer(
                                          vip: value["v"] ?? "",
                                          width: 35.w,
                                          height: 16.h,
                                        ),
                                      if (value["v"] != "") 5.wBox,
                                      if (value["rL"] != "")
                                        LevelContainer(
                                          image: value['rL'] ?? "",
                                          isComment: true,
                                          width: 35.w,
                                          height: 25.h,
                                        ),
                                      if (value["sL"] != "") 5.wBox,
                                      if (value["sL"] != "")
                                        LevelContainer(
                                          image: value["sL"] ?? "",
                                          isComment: true,
                                          width: 35.w,
                                          height: 25.h,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              3.hBox,
                              value["bu"] == null || value["bu"] == ""
                                  ? Container(
                                      decoration: BoxDecoration(
                                        borderRadius: 3.radius,
                                        color: const Color(0xFFD9D9D9)
                                            .withValues(alpha: (0.25)),
                                      ),
                                      child: Padding(
                                        padding: context.paddingAll(5),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _buildMessageBody(
                                              context,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : ImageViewWidget(
                                      url: value["bu"] ?? "",
                                      width: ScreenUtil().screenWidth,
                                      boxFit: BoxFit.fill,
                                      isBubble: true,
                                      isFromRoom: true,
                                      child: Padding(
                                        padding: padding != null
                                            ? EdgeInsets.only(
                                                top: padding.top,
                                                bottom: padding.bottom,
                                                left: padding.left,
                                                right: padding.right,
                                              )
                                            : context.paddingOnly(
                                                end: 15,
                                                start: 15,
                                                bottom: 15,
                                                top: 20,
                                              ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _buildMessageBody(
                                              context,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildMessageBody(
    BuildContext context,
  ) {
    if (widget.message?.message.contains("Entered the room") ?? false) {
      return Padding(
        padding: EdgeInsets.only(left: 8.w, right: 8.w),
        child: Text.rich(
          _textStyle(
            Methods.getLang() == 'ar'
                ? "${widget.message?.user.name ?? ""} ${StringManager.enterTheRoom.tr()}"
                : widget.message?.message ?? "",
            mentionStyle:
                context.bodyMedium.size(13).colorExt(ColorManager.primary),
            defaultStyle:
                context.bodyMedium.size(13).colorExt(ColorManager.whiteColor),
          ),
        ),
      );
    } else if (widget.message?.attributes['gameType'] == "Lucky Number") {
      return Padding(
        padding: context.paddingSymmetric(horizontal: 8.0),
        child: LuckyNumberGameBody(
          key: ValueKey('lucky_${widget.message?.messageID ?? ''}'),
          randomNum: widget.message?.message ?? "",
        ),
      );
    } else if (widget.message?.attributes['gameType'] == "Dice") {
      return DiceGameBody(
        key: ValueKey('dice_${widget.message?.messageID ?? ''}'),
        randomNum: int.parse(widget.message?.message ?? "0"),
      );
    } else if (widget.message?.attributes['gameType'] == "RPS") {
      return RockPaperScissorsGameBody(
        key: ValueKey('rps_${widget.message?.messageID ?? ''}'),
        randomNum: int.parse(widget.message?.message ?? "0"),
      );
    } else {
      return Padding(
        padding: context.paddingSymmetric(horizontal: 8.0),
        child: Text.rich(
          _textStyle(
            formatMessage(widget.message),
            mentionStyle:
                context.bodyMedium.size(13).colorExt(ColorManager.primary),
            defaultStyle:
                context.bodyMedium.size(13).colorExt(ColorManager.white),
          ),
        ),
      );
    }
  }

  TextSpan _textStyle(
    String text, {
    required TextStyle mentionStyle,
    required TextStyle defaultStyle,
  }) {
    final mentionRegex = RegExp(r'@\w+');
    final spans = <TextSpan>[];

    text.splitMapJoin(
      mentionRegex,
      onMatch: (match) {
        spans.add(TextSpan(
          text: match[0],
          style: mentionStyle,
        ));
        return '';
      },
      onNonMatch: (nonMatch) {
        spans.add(
          TextSpan(
            text: nonMatch,
            style: defaultStyle,
          ),
        );
        return '';
      },
    );

    return TextSpan(children: spans);
  }
}
