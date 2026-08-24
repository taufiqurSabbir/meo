part of 'layout_bloc.dart';

class LayoutState extends Equatable {
  final List<Widget> pages;
  final int currentIndex;

  const LayoutState({
    this.pages = const [
      HomePage(),
      SizedBox(),
      ChatsPage(),
      MomentPage(),
      ProfilePage(),
    ],
    this.currentIndex = 0,
  });

  LayoutState copyWith({
    int? currentIndex,
  }) {
    return LayoutState(
      currentIndex: currentIndex ?? this.currentIndex,
      pages: pages,
    );
  }

  @override
  List<Object?> get props => [currentIndex, pages];
}
