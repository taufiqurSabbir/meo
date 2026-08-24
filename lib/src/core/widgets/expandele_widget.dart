import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';

class ExpandableWidget<T> extends StatefulWidget {
  const ExpandableWidget({
    super.key,
    required this.data,
    required this.onSelectedValue,
    this.selectedIds,
    this.borderColor,
    this.titleColor,
    this.iconColor,
    this.backgroundColor,
    this.isShowLeading = false,
    required this.title, this.borderRadius,
  });

  final List<T> data;
  final String title;
  final ValueChanged<T> onSelectedValue;
  final List<T>? selectedIds;
  final Color? borderColor;
  final Color? titleColor;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool isShowLeading;
  final BorderRadius? borderRadius;

  @override
  State<ExpandableWidget<T>> createState() => _ExpandableWidgetState<T>();
}

class _ExpandableWidgetState<T> extends State<ExpandableWidget<T>> {
  final ExpansionTileController controller = ExpansionTileController();
  // Store the currently selected value
  T? _selectedValue;

  @override
  void initState() {
    super.initState();
    if (widget.selectedIds != null && widget.selectedIds!.isNotEmpty) {
      isItemSelected(widget.selectedIds!.first);
    }
  }

  bool isItemSelected(T item) {
    if (widget.selectedIds != null && widget.selectedIds!.isNotEmpty) {
      _selectedValue = item;
      setState(() {});
      return widget.selectedIds!.contains(item);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      controller: controller,
      childrenPadding: context.paddingOnly(start: 5, end: 5),
      tilePadding:
          context.paddingOnly(start: 15, top: -2.5, end: 15, bottom: -2.5),
      iconColor: widget.iconColor ?? ColorManager.primary,
      clipBehavior: Clip.hardEdge,
      collapsedBackgroundColor: widget.backgroundColor ?? ColorManager.offWhite,
      backgroundColor: widget.backgroundColor ?? ColorManager.offWhite,
      collapsedIconColor: widget.iconColor ?? Colors.black,
      collapsedShape: RoundedRectangleBorder(
        borderRadius:widget.borderRadius ?? 40.radius,
        side: BorderSide(color: widget.borderColor ?? ColorManager.grey),
      ),
      shape: RoundedRectangleBorder(
        borderRadius:widget.borderRadius ?? 40.radius,
        side: BorderSide(
            width: 1.5, color: widget.borderColor ?? ColorManager.grey),
      ),
      title: TextWidget(
        _selectedValue != null
            ? '${(_selectedValue as dynamic).memberName}'
            : widget.title,
        style: context.bodySmall.colorExt(
          widget.titleColor ?? ColorManager.blackColor..withValues(alpha: 0.5),
        ),
      ),
      children: List.generate(
        widget.data.length,
            (index) {
          final T item = widget.data[index];
          final bool isSelected = isItemSelected(item);
          return ListTile(
            dense: true,
            contentPadding: context.paddingSymmetric(horizontal: 20),
            onTap: () {
              if (!isSelected) {
                widget.onSelectedValue(item);
                _selectedValue = item;
                controller.collapse();
                setState(() {});
              }
            },
            title: TextWidget(
              '${(item as dynamic).memberName}',
              // item.toString(),
              style: context.bodyMedium
                  .copyWith(fontSize: 15.sp)
                  .colorExt(widget.titleColor ?? ColorManager.blackColor..withValues(alpha: 0.8)),
            ),
            trailing: isSelected
                ? Icon(
              CupertinoIcons.check_mark_circled_solid,
              color: widget.iconColor,
              size: 22.w,
            )
                : null,
          );
        },
      ),
    );
  }
}

