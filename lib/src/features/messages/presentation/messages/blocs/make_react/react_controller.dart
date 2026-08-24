import 'package:reaction_askany/models/emotions.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class ReactController {
  ReactController._privateConstructor();

  static final ReactController _instance =
  ReactController._privateConstructor();

  static ReactController get instance => _instance;

  final List<Emotions> _emojis = [];
  List<Emotions> get emojis => _emojis;

  void createEmojisList(MessagesEntity entity) {
    _emojis.clear();

    if (entity.reacts != null) {
      for (ReactEntity element in entity.reacts ?? []) {
        _emojis.add(_reactType(element.react));
      }
    }
  }

  Emotions _reactType(String reactType) {
    switch (reactType) {
      case "like":
        return Emotions.like;
      case "wow":
        return Emotions.wow;
      case "love":
        return Emotions.love;
      case "care":
        return Emotions.care;
      case "angry":
        return Emotions.angry;
      case "haha":
        return Emotions.haha;
      default:
        return Emotions.like;
    }
  }

  String _convertReactFromEnumToStringKey(Emotions emotion) {
    switch (emotion) {
      case Emotions.like:
        return 'like';
      case Emotions.wow:
        return 'wow';
      case Emotions.haha:
        return 'haha';
      case Emotions.angry:
        return 'angry';
      case Emotions.care:
        return 'care';
      case Emotions.love:
        return 'love';
      }
  }

  Emotions? emotionPicked(MessagesEntity entity) {
    if (entity.reacts != null) {
      for (final element in entity.reacts!) {
        if (element.userReact?.userId == MyDataModel.getInstance().id) {
          return _reactType(element.react);
        }
      }
    }
    return null;
  }

  void handlePressed(MessagesEntity entity, Emotions emotion) {
    di<MakeReactBloc>().add(
      MakeReactEvent(
        params: MakeReactParamsUC(
          messageId: int.parse('${entity.id}'),
          react: _convertReactFromEnumToStringKey(emotion),
        ),
      ),
    );
    if (entity.reacts == null || entity.reacts?.isEmpty == true) {
      di<FetchMessagesBloc>().add(
        LocalUpdateReactMessagesEvent(
          reactType: _convertReactFromEnumToStringKey(emotion),
        ),
      );
    } else {
      for (ReactEntity _ in entity.reacts ?? []) {
        di<FetchMessagesBloc>().add(
          LocalUpdateReactMessagesEvent(
            reactType: _convertReactFromEnumToStringKey(emotion),
          ),
        );
      }
    }
    di<ToggleAppBarBloc>().add(const InitAppBarEvent());
  }
}