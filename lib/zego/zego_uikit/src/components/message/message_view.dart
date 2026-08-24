import 'dart:async';
import 'dart:developer';

import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';
import 'package:general/src/features/room/room.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class ZegoInRoomMessageView extends StatefulWidget {
  final Stream<List<ZegoInRoomMessage>> stream;
  final List<ZegoInRoomMessage> historyMessages;
  final ZegoInRoomMessageItemBuilder itemBuilder;
  final bool scrollable;

  const ZegoInRoomMessageView({
    super.key,
    required this.stream,
    required this.itemBuilder,
    this.scrollable = true,
    this.historyMessages = const [],
  });

  @override
  State<ZegoInRoomMessageView> createState() => _ZegoInRoomMessageViewState();
}

class _ZegoInRoomMessageViewState extends State<ZegoInRoomMessageView>
    with
        AutomaticKeepAliveClientMixin,
        WidgetsBindingObserver,
        TickerProviderStateMixin {
  // ==================== Constants ====================
  static const Duration _scrollAnimationDuration = Duration(milliseconds: 300);
  static const Duration _scrollWaitDelay = Duration(milliseconds: 100);

  // ==================== Stream & Controllers ====================
  StreamSubscription<dynamic>? _streamSubscription;
  late TabController _tabController;

  // Item Scroll Controllers (for scrollable_positioned_list)
  late ItemScrollController _allItemScrollController;
  late ItemScrollController _messageItemScrollController;
  late ItemScrollController _giftItemScrollController;
  late ItemScrollController _gamesItemScrollController;

  // Item Position Listeners
  late ItemPositionsListener _allItemPositionsListener;
  late ItemPositionsListener _messageItemPositionsListener;
  late ItemPositionsListener _giftItemPositionsListener;
  late ItemPositionsListener _gamesItemPositionsListener;

  // ==================== State Management ====================
  final _messagesNotifier = ValueNotifier<List<ZegoInRoomMessage>>([]);
  final _autoScrollPausedNotifier = ValueNotifier<bool>(false);
  final _showScrollToBottomButton = ValueNotifier<bool>(false);
  final _newMessagesCounter = ValueNotifier<int>(0);
  final _newMentionedMessagesCounter = ValueNotifier<int>(0);

  // ==================== Mention Tracking ====================
  final List<int> _mentionedMessageIndices = [];
  int _lastProcessedIndex = -1;

  // ==================== Lifecycle Methods ====================
  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupListeners();
    _loadInitialMessages();
  }

  @override
  void dispose() {
    _cleanupResources();
    super.dispose();
  }


  @override
  bool get wantKeepAlive => true;

  // ==================== Initialization ====================
  void _initializeControllers() {
    _allItemScrollController = ItemScrollController();
    _messageItemScrollController = ItemScrollController();
    _giftItemScrollController = ItemScrollController();
    _gamesItemScrollController = ItemScrollController();

    _allItemPositionsListener = ItemPositionsListener.create();
    _messageItemPositionsListener = ItemPositionsListener.create();
    _giftItemPositionsListener = ItemPositionsListener.create();
    _gamesItemPositionsListener = ItemPositionsListener.create();

    _tabController = TabController(length: 4, vsync: this);
  }

  void _setupListeners() {
    WidgetsBinding.instance.addObserver(this);
    _tabController.addListener(_onTabChanged);
    _activePositionsListener.itemPositions.addListener(_handleUserScroll);
    _streamSubscription = widget.stream.listen(_onMessageUpdate);
  }

  void _loadInitialMessages() {
    _messagesNotifier.value = List.from(widget.historyMessages);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottomInstant();
    });
  }

  void _cleanupResources() {
    WidgetsBinding.instance.removeObserver(this);
    _streamSubscription?.cancel();

    // Dispose notifiers
    _messagesNotifier.dispose();
    _autoScrollPausedNotifier.dispose();
    _showScrollToBottomButton.dispose();
    _newMessagesCounter.dispose();
    _newMentionedMessagesCounter.dispose();

    // Dispose tab controller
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
        return _messageItemScrollController;
      case 2:
        return _giftItemScrollController;
      case 3:
        return _gamesItemScrollController;
      default:
        return _allItemScrollController;
    }
  }

  ItemPositionsListener _getPositionsListenerByIndex(int index) {
    switch (index) {
      case 0:
        return _allItemPositionsListener;
      case 1:
        return _messageItemPositionsListener;
      case 2:
        return _giftItemPositionsListener;
      case 3:
        return _gamesItemPositionsListener;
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
    final distanceFromBottom = totalItems - lastVisibleIndex - 1;
    final isUserNotAtBottom =
        distanceFromBottom > 2; // Consider within 2 items as "at bottom"

    // Update auto-scroll pause state
    if (isUserNotAtBottom != _autoScrollPausedNotifier.value) {
      _autoScrollPausedNotifier.value = isUserNotAtBottom;

      if (!isUserNotAtBottom) {
        _newMessagesCounter.value = 0;
      }
    }

    // Update scroll button visibility
    _showScrollToBottomButton.value = isUserNotAtBottom;
  }

  int _getCurrentMessageCount() {
    final messages = _messagesNotifier.value;
    switch (_tabController.index) {
      case 0:
        return messages.length +
            3; // All messages + 2 default messages + spacing
      case 1:
        return _filterMessagesByType(messages, 'message').length;
      case 2:
        return _filterMessagesByType(messages, 'gift').length;
      case 3:
        return _filterMessagesByType(messages, 'games').length;
      default:
        return messages.length;
    }
  }

  void _scrollToBottomInstant() {
    final itemCount = _getCurrentMessageCount();
    if (itemCount > 0) {
      try {
        _activeController.jumpTo(index: itemCount - 1);
      } catch (e) {
        log('Error jumping to bottom: $e');
      }
    }
    _resetCounters();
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
    _newMessagesCounter.value = 0;
    _newMentionedMessagesCounter.value = 0;
  }

  // ==================== Message Management ====================
  void _onMessageUpdate(List<ZegoInRoomMessage> newMessages) {
    final previousMessages = _messagesNotifier.value;
    final isNewMessage = newMessages.length > previousMessages.length;

    _messagesNotifier.value = List.from(newMessages);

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
      _autoScrollPausedNotifier.value = false;
      _scrollToBottomSmoothly();
    } else if (_autoScrollPausedNotifier.value) {
      _newMessagesCounter.value++;
    } else {
      _scrollToBottomSmoothly();
    }
  }

  // ==================== Mention Management ====================
  void _updateMentionCounter(List<ZegoInRoomMessage> messages) {
    final name = MyDataModel.getInstance().name?.replaceAll(' ', '_');
    if (name == null || name.isEmpty || messages.isEmpty) return;

    for (int i = _lastProcessedIndex + 1; i < messages.length; i++) {
      final msg = messages[i];
      if (msg.message.contains('@$name')) {
        log("Mention found at index: $i");
        _mentionedMessageIndices.add(i);
        _newMentionedMessagesCounter.value++;
      }
    }

    _lastProcessedIndex = messages.length - 1;
  }

  void _goToFirstMention() {
    if (_mentionedMessageIndices.isEmpty) {
      return;
    }

    final positions = _activePositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    final lastVisibleIndex = positions
        .where((position) => position.itemTrailingEdge > 0)
        .map((position) => position.index)
        .reduce((a, b) => a > b ? a : b);

    final totalItems = _getCurrentMessageCount();
    final distanceFromBottom = totalItems - lastVisibleIndex - 1;
    final isAtBottom = distanceFromBottom <= 2;

    if (isAtBottom) return;

    final targetIndex = _mentionedMessageIndices.removeAt(0);

    // For "All" tab, add offset of 2 for the default messages
    final scrollIndex =
        _tabController.index == 0 ? targetIndex + 2 : targetIndex;

    try {
      _activeController.scrollTo(
        index: scrollIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        alignment: 0.1, // Align near top for better visibility
      );
    } catch (e) {
      log('Error scrolling to mention: $e');
    }

    if (_newMentionedMessagesCounter.value > 0) {
      _newMentionedMessagesCounter.value--;
    }
  }

  // ==================== Message Filtering ====================
  List<ZegoInRoomMessage> _filterMessagesByType(
      List<ZegoInRoomMessage> messages, String type) {
    return messages.where((msg) => msg.attributes['type'] == type).toList();
  }

  // ==================== UI Build Methods ====================
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ValueListenableBuilder<List<ZegoInRoomMessage>>(
      valueListenable: _messagesNotifier,
      builder: (context, messageList, child) {
        final allMessages = messageList;
        final messageMessages = _filterMessagesByType(messageList, 'message');
        final giftMessages = _filterMessagesByType(messageList, 'gift');
        final gamesMessages = _filterMessagesByType(messageList, 'games');

        _updateMentionCounter(allMessages);

        return MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: ValueListenableBuilder(
            valueListenable: PkController.showPK,
            builder: (context, isShowPK, _) {
              return ConstrainedBox(
                constraints: BoxConstraints.loose(_getConstraints(isShowPK)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      children: [
                        _buildTabBar(),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildAllMessagesList(allMessages),
                              _buildMessageList(
                                messageMessages,
                                _messageItemScrollController,
                                _messageItemPositionsListener,
                                'chat_tab',
                              ),
                              _buildMessageList(
                                giftMessages,
                                _giftItemScrollController,
                                _giftItemPositionsListener,
                                'gift_tab',
                              ),
                              _buildMessageList(
                                gamesMessages,
                                _gamesItemScrollController,
                                _gamesItemPositionsListener,
                                'games_tab',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    _buildFloatingButtons(allMessages),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Size _getConstraints(bool isShowPK) {
    final layoutMode = RoomData.instance.kLayoutMode;

    if (layoutMode == LayoutMode.seats9) {
      return isShowPK ? Size(550.zW, 520.zH) : Size(550.zW, 600.zH);
    } else if (layoutMode == LayoutMode.seats16) {
      return Size(550.zW, 450.zH);
    }
    return Size(550.zW, 600.zH);
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.3),
            Colors.transparent,
          ],
        ),
      ),
      child: SizedBox(
        width: Methods.getLang() == 'ar'
            ? ScreenUtil().screenWidth * 0.6
            : ScreenUtil().screenWidth * 0.65,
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
            Tab(text: StringManager.games.tr()),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingButtons(List<ZegoInRoomMessage> allMessages) {
    return Positioned(
      bottom: 45,
      right: 0,
      child: Column(
        children: [
          _buildScrollDownButton(),
          5.hBox,
          _buildNewMessagesCounter(),
          5.hBox,
          _buildMentionButton(allMessages),
        ],
      ),
    );
  }

  Widget _buildScrollDownButton() {
    return ValueListenableBuilder(
      valueListenable: _showScrollToBottomButton,
      builder: (context, show, _) {
        if (!show) return const SizedBox.shrink();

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
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildNewMessagesCounter() {
    return ValueListenableBuilder(
      valueListenable: _newMessagesCounter,
      builder: (context, count, _) {
        if (count == 0) return const SizedBox();

        return GestureDetector(
          onTap: _scrollToBottomSmoothly,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ColorManager.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(color: ColorManager.buttonTextColor),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMentionButton(List<ZegoInRoomMessage> allMessages) {
    return ValueListenableBuilder<int>(
      valueListenable: _newMentionedMessagesCounter,
      builder: (context, count, _) {
        if (count == 0) return const SizedBox();

        return GestureDetector(
          onTap: _goToFirstMention,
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
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.alternate_email,
                  color: Colors.white,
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

  Widget _buildAllMessagesList(List<ZegoInRoomMessage> allMessages) {
    return ScrollablePositionedList.builder(
      key: const PageStorageKey('all_messages_list_v2'),
      itemScrollController: _allItemScrollController,
      itemPositionsListener: _allItemPositionsListener,
      physics: widget.scrollable
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount: allMessages.length + 3,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildDefaultMessageBody(
            imagePath: AssetsManager.logo,
            text: RoomData.instance.room.roomRule,
          );
        } else if (index == 1) {
          return _buildDefaultMessageBody(
            imagePath: AssetsManager.roomIntroMessageIcon,
            text:
                "${StringManager.roomIntro.tr()} \n${RoomData.instance.room.roomIntro ?? ""}",
          );
        } else if (index == allMessages.length + 2) {
          return 15.hBox;
        } else {
          final message = allMessages[index - 2];
          return widget.itemBuilder(
              context, message, RoomData.instance.localUsersInRoom);
        }
      },
    );
  }

  Widget _buildMessageList(
    List<ZegoInRoomMessage> list,
    ItemScrollController controller,
    ItemPositionsListener positionsListener,
    String storageKey,
  ) {
    return ScrollablePositionedList.builder(
      key: PageStorageKey('${storageKey}_v2'),
      itemScrollController: controller,
      itemPositionsListener: positionsListener,
      physics: widget.scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final message = list[index];
        return widget.itemBuilder(
          context,
          message,
          RoomData.instance.localUsersInRoom,
        );
      },
    );
  }

  Widget _buildDefaultMessageBody({
    required String imagePath,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(5),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: 3.radius,
        color: const Color(0xFFD9D9D9).withOpacity(0.25),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 37.w,
            height: 37.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(image: AssetImage(imagePath)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: ColorManager.whiteColor,
                fontSize: 12.sp,
              ),
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }
}
