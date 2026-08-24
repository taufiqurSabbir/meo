import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/level_container.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room_live/compnents/messages/controller/messages_model.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class CommentItemBuilder extends StatelessWidget {
  const CommentItemBuilder({
    super.key,
    required this.isExpanded,
    required this.message,
    required this.snapshot,
    this.padding,
  });

  final bool isExpanded;
  final ChatMessage message;
  final UserInRoomModel snapshot;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    if ((snapshot.bubble ?? "") != "") {
      return ImageViewWidget(
        url: snapshot.bubble ?? "",
        width: ScreenUtil().screenWidth,
        boxFit: BoxFit.fill,
        isBubble: true,
        isFromRoom: true,
        child: Padding(
          padding: padding != null
              ? EdgeInsets.only(
                  top: padding!.top,
                  bottom: padding!.bottom,
                  left: padding!.left + 5,
                  right: padding!.right + 5,
                )
              : context.paddingOnly(
                  end: 15,
                  start: 15,
                  bottom: 15,
                  top: 20,
                ),
          child: messageBodyWidget(
            snapshot: snapshot,
            message: message,
            context: context,
          ),
        ),
      );
    } else {
      return Container(
        padding: context.paddingSymmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: 3.radius,
          color: const Color(0xFFD9D9D9).withValues(alpha: (0.25)),
        ),
        child: messageBodyWidget(
          snapshot: snapshot,
          message: message,
          context: context,
        ),
      );
    }
  }
}

Widget messageBodyWidget({
  required UserInRoomModel snapshot,
  required ChatMessage message,
  required BuildContext context,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              children: [
                GradientTextVip(
                  width: 100.w,
                  isVip: snapshot.vipColorName != null &&
                      (snapshot.vipColorName ?? '').startsWith('#'),
                  text: message.senderName,
                  color: Methods.safeHexColor(snapshot.vipColorName) ??
                      ColorManager.white,
                  mainAxisAlignment: MainAxisAlignment.start,
                  textAlign: TextAlign.center,
                  textStyle: context.bodyMedium.w500.size(14).colorExt(
                      Methods.safeHexColor(snapshot.vipColorName) ??
                          ColorManager.white),
                ),
                5.wBox,
                Row(
                  children: [
                    LevelContainer(
                      image: snapshot.senderLevelImage ?? "",
                      width: 30.w,
                      height: 12.h,
                    ),
                    5.wBox,
                    LevelContainer(
                      image: snapshot.receiverLevelImage ?? "",
                      width: 30.w,
                      height: 12.h,
                    ),
                    if ((snapshot.vipImage ?? "") != "") 5.wBox,
                    if ((snapshot.vipImage ?? "") != "")
                      ImageViewWidget(
                        url: snapshot.vipImage ?? "",
                        width: 30.w,
                        height: 12.h,
                        boxFit: BoxFit.fill,
                        radius: 20,
                      ),
                  ],
                ),
              ],
            ),
            10.hBox,
            isEmojie(message.text)
                ? Container(
                    child:
                        Methods().isSvgaFile(getEmojiFromMessage(message.text))
                            ? CacheSvgaWidget(
                                height: 50.h,
                                width: 50.w,
                                url: EndPoints.getImage(
                                    getEmojiFromMessage(message.text)),
                              )
                            : ImageViewWidget(
                                height: 50.h,
                                width: 50.w,
                                url: EndPoints.getImage(
                                    getEmojiFromMessage(message.text)),
                                boxFit: BoxFit.contain,
                              ),
                  )
                : ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 1.w,
                      maxWidth: MediaQuery.sizeOf(context).width * .65,
                    ),
                    child: buildDynamicText(
                      formatMessage(message),
                      mentionStyle: context.bodyMedium
                          .size(13)
                          .colorExt(ColorManager.primary),
                      defaultStyle: context.bodyMedium
                          .size(13)
                          .colorExt(ColorManager.whiteColor),
                    ),
                  ),
          ],
        ),
      ),
    ],
  );
}

Text buildDynamicText(
  String text, {
  required TextStyle mentionStyle,
  required TextStyle defaultStyle,
}) {
  final mentionRegex = RegExp(r'@\w+'); // Match @mentions
  final spans = <TextSpan>[];

  text.splitMapJoin(
    mentionRegex,
    onMatch: (match) {
      spans.add(TextSpan(
        text: match[0], // The @mention text
        style: mentionStyle,
      ));
      return ''; // We handled this match
    },
    onNonMatch: (nonMatch) {
      spans.add(TextSpan(
        text: nonMatch, // Text outside mentions

        style: defaultStyle,
      ));
      return ''; // We handled this non-match
    },
  );

  return Text.rich(
    TextSpan(children: spans),
    softWrap: true,
    overflow: TextOverflow.visible,
  );
}

bool isEmojie(String message) {
  return message.startsWith(MainController.sendEmojieKey);
}

String getEmojiFromMessage(String message) {
  return message.replaceFirst(MainController.sendEmojieKey, "");
}

String formatMessage(ChatMessage? message) {
  final arabicPattern = RegExp(r'ارسل هدية\s+قيمتها');
  final englishPattern = RegExp(r'Send a gift its value');
  final msg = message?.text ?? '';
  if (arabicPattern.hasMatch(msg) || englishPattern.hasMatch(msg)) {
    final giftData = extractGiftInfo(msg);

    if (giftData.isEmpty) return msg;

    if (Methods.getLang() == 'en') {
      return '${giftData['count']} x Send a gift its value ${giftData['price']} to ${giftData['name']}';
    } else {
      return '${giftData['count']} x ارسل هدية قيمتها ${giftData['price']} إلى ${giftData['name']}';
    }
  }

  return filterArabicBadWords(
    message?.text ?? "",
    StringManager.arabicBadWords,
  );
}

Map<String, dynamic> extractGiftInfo(String text) {
  final normalizedText = text.trim();

  final patterns = [
    {
      'regex': RegExp(r'^(\d+)\s*x\s*ارسل هدية\s*قيمتها\s*(\d+)\s*الى\s*(.+)$',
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
