import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/country_icon.dart';

class ExpandableWidget<T> extends StatefulWidget {
  const ExpandableWidget({
    super.key,
    required this.data,
    required this.title,
    required this.onSelectedValue,
    this.selectedIds,
    this.borderColor,
    this.backgroundColor,
    this.titlleColor,
    this.borderRadius,
    this.maxHeight = 150, // Add maxHeight parameter
  });

  final List<T> data;
  final String title;
  final ValueChanged<T> onSelectedValue;
  final List<T>? selectedIds;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? titlleColor;
  final BorderRadiusGeometry? borderRadius;
  final double maxHeight; // Specify a default max height

  @override
  State<ExpandableWidget<T>> createState() => _ExpandableWidgetState<T>();
}

class _ExpandableWidgetState<T> extends State<ExpandableWidget<T>> {
  final ExpansionTileController _controller = ExpansionTileController();
  final TextEditingController _searchController = TextEditingController();
  late final ValueNotifier<List<T>> _filteredDataNotifier;

  @override
  void initState() {
    super.initState();
    _filteredDataNotifier = ValueNotifier(widget.data);
    _searchController.addListener(_filterList);
  }

  void _filterList() {
    final filteredData = widget.data
        .where((item) => (item as dynamic)
            .memberName
            .toLowerCase()
            .contains(_searchController.text.toLowerCase()))
        .toList();
    _filteredDataNotifier.value = filteredData.take(3).toList();
  }

  bool isItemSelected(T item) {
    return widget.selectedIds != null && widget.selectedIds!.contains(item);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filteredDataNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      controller: _controller,
      iconColor: widget.titlleColor ?? Theme.of(context).primaryColor,
      collapsedIconColor: widget.titlleColor ?? Theme.of(context).primaryColor,
      onExpansionChanged: (expanded) {
        _filteredDataNotifier.value = widget.data;
      },
      childrenPadding: context.paddingSymmetric(horizontal: 15),
      tilePadding: context.paddingSymmetric(horizontal: 15),
      collapsedBackgroundColor: widget.backgroundColor ?? Colors.grey,
      backgroundColor: widget.backgroundColor ?? Colors.grey,
      shape: RoundedRectangleBorder(
        borderRadius:widget.borderRadius?? BorderRadius.circular(10),
        side: BorderSide(
          width: 1.5,
          color: widget.borderColor ?? Colors.grey..withValues(alpha: (0.5 )),

        ),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: widget.borderRadius??BorderRadius.circular(10),
        side: BorderSide(
          color: widget.borderColor ?? Colors.grey..withValues(alpha: (0.1 )),
        ),
      ),
      title: Text(
        widget.title,
        style: context.bodyMedium.w600
            .size(14)
            .colorExt(widget.titlleColor ?? ColorManager.blackColor),
        // overflow: TextOverflow.ellipsis,
      ),
      children: [
        Padding(
          padding: context.paddingSymmetric(vertical: 5),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: '${StringManager.search.tr()}...',
              prefixIcon: Icon(
                Icons.search,
                color: ColorManager.black..withValues(alpha: 0.5 ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        ValueListenableBuilder<List<T>>(
          valueListenable: _filteredDataNotifier,
          builder: (context, filteredData, child) {
            return SizedBox(
              height: widget.maxHeight, // Set maximum height
              child: SingleChildScrollView(
                child: Column(
                  children: List.generate(
                    filteredData.length,
                    (index) {
                      final T item = filteredData[index];
                      final bool isSelected = isItemSelected(item);

                      return ListTile(
                        dense: true,
                        contentPadding: context.paddingSymmetric(horizontal: 5),
                        leading: CountryIcon(
                          country: (item as dynamic).photo,
                          boxFit: BoxFit.fill,
                          borderRadius: 4.radius,
                          imageSize: 20.w,
                        ),
                        onTap: () {
                          widget.onSelectedValue(item);
                          _controller.collapse();
                          if (_searchController.text.isNotEmpty) {
                            _searchController.clear();
                          }
                        },
                        title: Text(
                          (item as dynamic).memberName,
                          style: context.bodyMedium.w600
                              .size(12)
                              .colorExt(ColorManager.blackColor),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.keyboard_arrow_down,
                                color: Theme.of(context).primaryColor,
                                size: 22,
                              )
                            : null,
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
