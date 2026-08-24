import 'package:flutter/material.dart';

class SwipeableVideoPage extends StatelessWidget {
  final String expectedDirection;
  final double dragDistance;
  final GestureDragStartCallback onDragStart;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;
  final Widget child;

  const SwipeableVideoPage({
    super.key,
    required this.expectedDirection,
    required this.dragDistance,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: onDragStart,
      onHorizontalDragUpdate: onDragUpdate,
      onHorizontalDragEnd: onDragEnd,
      child: child,
    );
  }
}
