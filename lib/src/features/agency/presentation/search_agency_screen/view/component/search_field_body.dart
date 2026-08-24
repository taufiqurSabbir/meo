part of 'package:general/src/features/agency/presentation/search_agency_screen/view/search_for_agency_screen.dart';

class _SearchFieldBody extends StatelessWidget {
  const _SearchFieldBody({required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextInputWidget(
        StringManager.pleaseEnterID.tr(),
        controller: searchController,
        hintStyle: context.bodyMedium.size(16).colorExt(ColorManager.greyTextColor),
        contentPadding: context.paddingSymmetric(horizontal: 10, vertical: 5),
        fillColor: ColorManager.greyTextColor.withValues(alpha: (0.1 )),
        border: OutlineInputBorder(
            borderSide: BorderSide.none, borderRadius: 30.radius,),
        enabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none, borderRadius: 30.radius,),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide.none, borderRadius: 30.radius,),
        errorBorder: OutlineInputBorder(
            borderSide: BorderSide.none, borderRadius: 30.radius,),
        focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide.none, borderRadius: 30.radius,),
        keyboardType: TextInputType.number,
        textStyle: context.bodyMedium.size(17).colorExt(ColorManager.blackColor),
        prefixIcon: Icon(
          CupertinoIcons.search,
          size: 20.h,
          color: ColorManager.grey,
        ),
      ),
    );
  }
}