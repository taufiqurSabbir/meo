import 'package:flutter/material.dart';
import 'package:general/src/core/constants/extensions.dart';

class GridViewWidget extends StatelessWidget {
  final int itemCount;
  final Widget? Function(BuildContext, int) itemBuilder;
  final bool isNeverScroll;
  final ScrollController? controller;

  const GridViewWidget({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.isNeverScroll = true,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: isNeverScroll,
      controller: controller,
      padding: context.paddingSymmetric(
        vertical: 10,
      ),
      physics: isNeverScroll == true
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 0,
        mainAxisSpacing: 0,
        childAspectRatio: 0.8,
      ),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
