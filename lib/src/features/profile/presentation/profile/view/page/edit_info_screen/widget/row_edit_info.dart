part of '../edit_profile_screen.dart';

class _RowEditInfo extends StatelessWidget {
  const _RowEditInfo({
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isFlagIcon,
    this.hasTrailing,
    this.isNeedTranslation,
  });

  final VoidCallback? onTap;
  final String? subtitle, trailing, title;
  final bool? hasTrailing, isFlagIcon, isNeedTranslation;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: 10.radius,
        ),
        padding: context.paddingSymmetric(vertical: 20, horizontal: 10),
        child: Row(
          children: [
            Expanded(
              child: TextWidget(
                subtitle!,
                style: context.bodyMedium
                    .size(16)
                    .colorExt(ColorManager.blackColor),
              ),
            ),
            isFlagIcon ?? false
                ? ImageViewWidget(height: 30, width: 30, url: title ?? '')
                : isNeedTranslation == true
                    ? ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 220.w),
                        child: TextWidget(
                          title!,
                          style: context.bodyMedium
                              .copyWith(overflow: TextOverflow.ellipsis)
                              .size(16)
                              .colorExt(ColorManager.blackColor),
                        ),
                      )
                    : ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 220.w),
                        child: Text(
                          title!,
                          style: context.bodyMedium
                              .copyWith(overflow: TextOverflow.ellipsis)
                              .size(16)
                              .colorExt(ColorManager.blackColor),
                        ),
                      ),
            10.wBox,
            hasTrailing == true
                ? Icon(
                    Icons.arrow_forward_ios,
                    color: ColorManager.black,
                    size: 16.h,
                  )
                : 15.wBox,
          ],
        ),
      ),
    );
  }
}
/*
ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.zero,
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: ColorManager.trailingColor,
          size: 16.h,
        ),
        title: Padding(
          padding: isPadding ?? true
              ? context.paddingOnly(bottom: 5.h)
              : context.paddingZero(),
          child: TextWidget(
            title!,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: ColorManager.textTabBar,
            ),
          ),
        ),
        dense: true,
        subtitle: TextWidget(
          subtitle!,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: ColorManager.lightGray99,
          ),
        ),
      ),
    
*/
/*
class _RowEditInfo extends StatelessWidget {
  final Widget widget;
  final String text;
  final VoidCallback? onPressed;
  const _RowEditInfo({
    required this.widget,
    required this.text,
     this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingAll(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           TextWidget(
                    text,
                    style: context.bodyMedium.size(14).w600.colorExt(ColorManager.white),
                  ),
            10.hBox,
          InkWell(
            borderRadius: 10.0.radius,
            onTap: onPressed,
            child: Container(
              height: 55.h,
                decoration: BoxDecoration(
                  color: ColorManager.profileCardColor.withOpacity(0.1),
                  borderRadius:10.radius,
                  border: Border.all(color: ColorManager.profileCardColor.withOpacity(0.3),),
                ),
            
              child: Padding(
                padding: context.paddingSymmetric(vertical: 5, horizontal: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    widget
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

*/
