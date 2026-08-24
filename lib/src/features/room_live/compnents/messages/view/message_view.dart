import 'dart:convert';
import 'dart:developer';

import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/messages/lucky_box_view.dart';
import 'package:general/src/features/room/presentation/component/messages/lucky_box_winner_view.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_bloc.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_state.dart';
import 'package:general/src/features/room_live/compnents/messages/controller/messages_model.dart';
import 'package:general/src/features/room_live/compnents/messages/view/comment_item.dart';
import 'package:general/src/features/room_live/compnents/messages/view/input_board.dart';
import 'package:general/src/features/room_live/compnents/profile/live_profile_body.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class MessageView extends StatefulWidget {
  final bool isHost;

  const MessageView({super.key, this.isHost = false});

  @override
  State<MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  // ==================== Constants ====================
  static const Duration _scrollAnimationDuration = Duration(milliseconds: 300);
  static const Duration _scrollWaitDelay = Duration(milliseconds: 100);

  // ==================== Controllers ====================
  late final MessagesBloc _messagesBloc;
  late TabController _tabController;

  // Item Scroll Controllers (for scrollable_positioned_list)
  late ItemScrollController _allItemScrollController;
  late ItemScrollController _textItemScrollController;
  late ItemScrollController _giftItemScrollController;

  // Item Position Listeners
  late ItemPositionsListener _allItemPositionsListener;
  late ItemPositionsListener _textItemPositionsListener;
  late ItemPositionsListener _giftItemPositionsListener;

  // ==================== State Management ====================
  late final ValueNotifier<bool> _isExpandedNotifier;
  late final ValueNotifier<int> newMessagesCounter;
  late final ValueNotifier<int> newMentionedMessagesCounter;
  final ValueNotifier<bool> autoScrollPausedNotifier = ValueNotifier(false);
  final ValueNotifier<bool> showScrollToBottomButton = ValueNotifier(false);

  // ==================== Message Tracking ====================
  List<ChatMessage> _currentMessages = [];
  List<ChatMessage> _currentTextMessages = [];
  List<ChatMessage> _currentGiftMessages = [];

  // ==================== Mention Tracking ====================
  final List<int> _mentionedMessageIndices = [];
  int _lastProcessedIndex = -1;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupListeners();
  }

  @override
  void dispose() {
    _cleanupResources();
    super.dispose();
  }

  // ==================== Initialization ====================
  void _initializeControllers() {
    _messagesBloc = di<MessagesBloc>();
    _isExpandedNotifier = ValueNotifier(false);
    newMessagesCounter = ValueNotifier(0);
    newMentionedMessagesCounter = ValueNotifier(0);

    _allItemScrollController = ItemScrollController();
    _textItemScrollController = ItemScrollController();
    _giftItemScrollController = ItemScrollController();

    _allItemPositionsListener = ItemPositionsListener.create();
    _textItemPositionsListener = ItemPositionsListener.create();
    _giftItemPositionsListener = ItemPositionsListener.create();

    _tabController = TabController(length: 3, vsync: this);
  }

  void _setupListeners() {
    _tabController.addListener(_onTabChanged);
    _allItemPositionsListener.itemPositions.addListener(_handleUserScroll);
  }

  void _cleanupResources() {
    _allItemPositionsListener.itemPositions.removeListener(_handleUserScroll);
    _textItemPositionsListener.itemPositions.removeListener(_handleUserScroll);
    _giftItemPositionsListener.itemPositions.removeListener(_handleUserScroll);

    _isExpandedNotifier.dispose();
    newMessagesCounter.dispose();
    newMentionedMessagesCounter.dispose();
    autoScrollPausedNotifier.dispose();
    showScrollToBottomButton.dispose();
    _tabController.dispose();
  }

  // ==================== Tab Management ====================
  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;

    final oldListener =
        _getPositionsListenerByIndex(_tabController.previousIndex);
    oldListener.itemPositions.removeListener(_handleUserScroll);

    final newListener = _activePositionsListener;
    newListener.itemPositions.addListener(_handleUserScroll);

    // Auto-scroll to bottom when switching tabs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waitAndScrollToBottom();
    });
  }

  Future<void> _waitAndScrollToBottom() async {
    await Future.delayed(_scrollWaitDelay);
    _scrollToBottomSmoothly();
  }

  ItemScrollController _getControllerByIndex(int index) {
    switch (index) {
      case 0:
        return _allItemScrollController;
      case 1:
        return _textItemScrollController;
      case 2:
        return _giftItemScrollController;
      default:
        return _allItemScrollController;
    }
  }

  ItemPositionsListener _getPositionsListenerByIndex(int index) {
    switch (index) {
      case 0:
        return _allItemPositionsListener;
      case 1:
        return _textItemPositionsListener;
      case 2:
        return _giftItemPositionsListener;
      default:
        return _allItemPositionsListener;
    }
  }

  ItemScrollController get _activeController =>
      _getControllerByIndex(_tabController.index);

  ItemPositionsListener get _activePositionsListener =>
      _getPositionsListenerByIndex(_tabController.index);

  // ==================== Scroll Management ====================
  void _handleUserScroll() {
    final positions = _activePositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    // Get the last visible item
    final lastVisibleIndex = positions
        .where((position) => position.itemTrailingEdge > 0)
        .map((position) => position.index)
        .reduce((a, b) => a > b ? a : b);

    final totalItems = _getCurrentMessageCount();
    if (totalItems == 0) return;

    final distanceFromBottom = totalItems - lastVisibleIndex - 1;
    final isUserNotAtBottom =
        distanceFromBottom > 2; // Consider within 2 items as "at bottom"

    // Update auto-scroll pause state
    if (isUserNotAtBottom != autoScrollPausedNotifier.value) {
      autoScrollPausedNotifier.value = isUserNotAtBottom;

      if (!isUserNotAtBottom) {
        newMessagesCounter.value = 0;
      }
    }

    // Update scroll button visibility
    showScrollToBottomButton.value = isUserNotAtBottom;
  }

  int _getCurrentMessageCount() {
    switch (_tabController.index) {
      case 0:
        return _currentMessages.length;
      case 1:
        return _currentTextMessages.length;
      case 2:
        return _currentGiftMessages.length;
      default:
        return _currentMessages.length;
    }
  }

  void _scrollToBottomSmoothly() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performScrollToBottom();
    });
  }

  Future<void> _performScrollToBottom() async {
    await Future.delayed(const Duration(milliseconds: 100));

    final itemCount = _getCurrentMessageCount();
    if (itemCount > 0) {
      try {
        await _activeController.scrollTo(
          index: itemCount - 1,
          duration: _scrollAnimationDuration,
          curve: Curves.easeOutCubic,
        );
      } catch (e) {
        log('Error scrolling to bottom: $e');
        // Fallback to jump
        try {
          _activeController.jumpTo(index: itemCount - 1);
        } catch (e) {
          log('Error jumping to bottom: $e');
        }
      }
    }

    _resetCounters();
  }

  void _resetCounters() {
    newMessagesCounter.value = 0;
    newMentionedMessagesCounter.value = 0;
  }

  // ==================== Message Management ====================
  void onMessageUpdate(
      List<ChatMessage> newMessages, List<ChatMessage> previousMessages) {
    final isNewMessage = newMessages.length > previousMessages.length;
    if (!isNewMessage) return;

    final positions = _activePositionsListener.itemPositions.value;
    if (positions.isEmpty) {
      _scrollToBottomSmoothly();
      return;
    }

    // Check if user is near bottom
    final lastVisibleIndex = positions
        .where((position) => position.itemTrailingEdge > 0)
        .map((position) => position.index)
        .reduce((a, b) => a > b ? a : b);

    final totalItems = _getCurrentMessageCount();
    final distanceFromBottom = totalItems - lastVisibleIndex - 1;
    final isAtBottom = distanceFromBottom <= 2;

    if (isAtBottom) {
      autoScrollPausedNotifier.value = false;
      _scrollToBottomSmoothly();
    } else if (autoScrollPausedNotifier.value) {
      newMessagesCounter.value++;
    } else {
      _scrollToBottomSmoothly();
    }
  }

  // ==================== Mention Management ====================
  void updateMentionCounter(List<ChatMessage> messages) {
    final name = MyDataModel.getInstance().name?.replaceAll(' ', '_');
    if (name == null || name.isEmpty || messages.isEmpty) return;

    for (int i = _lastProcessedIndex + 1; i < messages.length; i++) {
      final msg = messages[i];
      if (msg.text.contains('@$name')) {
        log("Mention found at index: $i");
        _mentionedMessageIndices.add(i);
        newMentionedMessagesCounter.value++;
      }
    }

    _lastProcessedIndex = messages.length - 1;
  }

  void goToFirstMention(List<ChatMessage> messages) {
    if (_mentionedMessageIndices.isEmpty) return;

    final positions = _activePositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    final lastVisibleIndex = positions
        .where((position) => position.itemTrailingEdge > 0)
        .map((position) => position.index)
        .reduce((a, b) => a > b ? a : b);

    final totalItems = messages.length;
    final distanceFromBottom = totalItems - lastVisibleIndex - 1;
    final isAtBottom = distanceFromBottom <= 2;

    if (isAtBottom) return;

    final targetIndex = _mentionedMessageIndices.removeAt(0);

    try {
      _activeController.scrollTo(
        index: targetIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        alignment: 0.1, // Align near top for better visibility
      );
    } catch (e) {
      log('Error scrolling to mention: $e');
    }

    if (newMentionedMessagesCounter.value > 0) {
      newMentionedMessagesCounter.value--;
    }
  }

  // ==================== UI Build Methods ====================
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ValueListenableBuilder<bool>(
      valueListenable: _isExpandedNotifier,
      builder: (context, expanded, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: MediaQuery.sizeOf(context).width * .65,
          height: expanded ? 500.h : 250.h,
          child: BlocConsumer<MessagesBloc, MessagesState>(
            bloc: _messagesBloc,
            listenWhen: (previous, current) =>
                current.messages.length != previous.messages.length,
            listener: (context, state) {
              if (state.messages.isNotEmpty) {
                final previousMessages = _currentMessages;
                _currentMessages = state.messages;
                _currentTextMessages = state.messages
                    .where((m) => !isGiftMessage(m.text))
                    .toList();
                _currentGiftMessages =
                    state.messages.where((m) => isGiftMessage(m.text)).toList();

                onMessageUpdate(state.messages, previousMessages);
                updateMentionCounter(state.messages);
              }
            },
            builder: (context, state) {
              final messages = state.messages;
              final textMessages = messages
                  .where((m) =>
                      !isGiftMessage(m.text) &&
                      m.text != StringManager.sendBoxMessageKey &&
                      m.text != StringManager.winInLuckyBoxMessageKey)
                  .toList();
              final giftMessages =
                  messages.where((m) => isGiftMessage(m.text)).toList();

              // Update current message lists
              _currentMessages = messages;
              _currentTextMessages = textMessages;
              _currentGiftMessages = giftMessages;

              return Stack(
                children: [
                  Column(
                    children: [
                      _buildTabBar(context),
                      10.hBox,
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            MessagesListView(
                              messages: messages,
                              itemScrollController: _allItemScrollController,
                              itemPositionsListener: _allItemPositionsListener,
                              isExpanded: expanded,
                              type: 'all',
                            ),
                            MessagesListView(
                              messages: textMessages,
                              itemScrollController: _textItemScrollController,
                              itemPositionsListener: _textItemPositionsListener,
                              isExpanded: expanded,
                              type: 'text',
                            ),
                            MessagesListView(
                              messages: giftMessages,
                              itemScrollController: _giftItemScrollController,
                              itemPositionsListener: _giftItemPositionsListener,
                              isExpanded: expanded,
                              type: 'gift',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  _buildFloatingButtons(messages),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorManager.black.withOpacity(0.3),
            ColorManager.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: ScreenUtil().screenWidth * 0.4,
            height: 45.h,
            child: TabBar(
              controller: _tabController,
              overlayColor: WidgetStateColor.transparent,
              indicatorSize: TabBarIndicatorSize.label,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicator: MDIndicator(
                indicatorColor: ColorManager.white,
                indicatorWidth: 17.w,
                indicatorHeight: 4.h,
                radius: 20,
              ),
              indicatorPadding:
                  EdgeInsets.symmetric(vertical: 5.h, horizontal: 7.w),
              dividerHeight: 0,
              indicatorColor: ColorManager.white,
              labelPadding: context.paddingSymmetric(horizontal: 11),
              unselectedLabelStyle: context.bodyMedium.w400
                  .colorExt(ColorManager.white.withOpacity(0.7))
                  .size(14),
              labelStyle:
                  context.bodyMedium.w600.size(14).colorExt(ColorManager.white),
              tabs: [
                Tab(text: StringManager.all.tr()),
                Tab(text: StringManager.chat.tr()),
                Tab(text: StringManager.gifts1.tr()),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Container(
              width: 30.w,
              height: 30.h,
              decoration: BoxDecoration(
                color: ColorManager.white.withOpacity(.5),
                borderRadius: BorderRadius.circular(50.r),
              ),
              child: InkWell(
                onTap: () =>
                    _isExpandedNotifier.value = !_isExpandedNotifier.value,
                child: Icon(
                  _isExpandedNotifier.value
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_up,
                  color: ColorManager.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingButtons(List<ChatMessage> messages) {
    return Positioned(
      bottom: 45,
      right: 0,
      child: Column(
        children: [
          _buildScrollDownButton(),
          5.hBox,
          _buildNewMessagesButton(),
          5.hBox,
          _buildMentionedMessagesButton(messages),
        ],
      ),
    );
  }

  Widget _buildNewMessagesButton() {
    return ValueListenableBuilder<int>(
      valueListenable: newMessagesCounter,
      builder: (context, value, _) {
        if (value == 0) return const SizedBox.shrink();

        return GestureDetector(
          onTap: _scrollToBottomSmoothly,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ColorManager.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$value',
              style: TextStyle(color: ColorManager.buttonTextColor),
            ),
          ),
        );
      },
    );
  }

  Widget _buildScrollDownButton() {
    return ValueListenableBuilder(
      valueListenable: showScrollToBottomButton,
      builder: (context, value, child) {
        if (!value) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: _scrollToBottomSmoothly,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: ColorManager.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.arrow_downward_rounded,
              color: ColorManager.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMentionedMessagesButton(List<ChatMessage> messages) {
    return ValueListenableBuilder<int>(
      valueListenable: newMentionedMessagesCounter,
      builder: (context, count, _) {
        if (count == 0) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () => goToFirstMention(messages),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: ColorManager.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: ColorManager.black.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.alternate_email,
                  color: ColorManager.white,
                  size: 18,
                ),
              ),
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==================== MessagesListView Widget ====================
class MessagesListView extends StatelessWidget {
  final List<ChatMessage> messages;
  final ItemScrollController itemScrollController;
  final ItemPositionsListener itemPositionsListener;
  final bool isExpanded;
  final String type;

  const MessagesListView({
    super.key,
    required this.messages,
    required this.itemScrollController,
    required this.itemPositionsListener,
    required this.isExpanded,
    required this.type,
  });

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

  @override
  Widget build(BuildContext context) {
    return ScrollablePositionedList.builder(
      key: PageStorageKey('messages_list_${type}_v2'),
      itemScrollController: itemScrollController,
      itemPositionsListener: itemPositionsListener,
      physics: const ClampingScrollPhysics(),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return FutureBuilder<Map<int, UserInRoomModel>>(
          future: getUsersByIds([message.senderId]),
          builder: (context, snapshot) {
            final fetchedUser =
                snapshot.data?[message.senderId] ?? const UserInRoomModel();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: message.text == StringManager.sendBoxMessageKey
                  ? LuckyBoxView(
                      data: message.data ?? {},
                      name: message.senderName,
                    )
                  : message.text == StringManager.winInLuckyBoxMessageKey
                      ? LuckyBoxWinnerView(
                          name: message.senderName,
                          coins: message.data?['coins'] ?? "0",
                        )
                      : InkWell(
                          onTap: snapshot.connectionState ==
                                      ConnectionState.done &&
                                  snapshot.hasData
                              ? () {
                                  showDialog(
                                    context: navKey.currentState!.context,
                                    builder: (context) => Dialog(
                                      backgroundColor: ColorManager.transparent,
                                      insetPadding: EdgeInsets.symmetric(
                                        horizontal:
                                            ScreenUtil().screenHeight / 60,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15.r),
                                      ),
                                      child: LiveProfileBody(
                                        userData: fetchedUser,
                                        roomData: RoomData.instance.room,
                                        isMyProfile: fetchedUser.id ==
                                            MyDataModel.getInstance().id,
                                        userId: fetchedUser.id.toString(),
                                      ),
                                    ),
                                  );
                                }
                              : null,
                          onLongPress: () {
                            String name =
                                (message.senderName).replaceAll(" ", "_");
                            if (name.isNotEmpty) {
                              Navigator.of(context).push(
                                ZegoLiveRoomInRoomMessageInputBoard(
                                  mention: "@$name",
                                ),
                              );
                            }
                          },
                          child: CommentItemBuilder(
                            message: message,
                            snapshot: fetchedUser,
                            isExpanded: isExpanded,
                            padding:
                                findBubblePaddingById(fetchedUser.bubbleId ?? 0)
                                    ?.edgeInsets,
                          ),
                        ),
            );
          },
        );
      },
    );
  }
}

// Helper functions
bool isGiftMessage(String text) {
  final arabicPattern =
      RegExp(r'^(\d+)\s*x\s*ارسل هدية\s*قيمتها\s*(\d+)\s*الى\s*(.+)$');
  final englishPattern =
      RegExp(r'^(\d+)\s*x\s*Send a gift\s*its value\s*(\d+)\s*to\s*(.+)$');
  return arabicPattern.hasMatch(text.trim()) ||
      englishPattern.hasMatch(text.trim());
}
