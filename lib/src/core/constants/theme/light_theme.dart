import 'package:general/src/core/index.dart';

class LightTheme {
  static final ThemeData theme = ThemeData(
    fontFamily: "NotoSans",
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: ColorManager.primary,
      secondary: ColorManager.secondaryColor,
    ),
    scaffoldBackgroundColor: ColorManager.offWhite,
    appBarTheme: const AppBarTheme(
      backgroundColor: ColorManager.black,
      surfaceTintColor: ColorManager.transparent,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: ColorManager.bottomNavColor,
    ),
    // textTheme: TextTheme(
    //   titleLarge: TextStyle(
    //     fontSize: 20.sp,
    //     fontWeight: FontWeight.w600,
    //     color: ColorManager.black,
    //   ),
    //   bodyLarge: TextStyle(
    //     fontSize: 16.sp,
    //     color: ColorManager.black,
    //   ),
    //   bodyMedium: TextStyle(
    //     fontSize: 14.sp,
    //     color: ColorManager.black,
    //   ),
    //   bodySmall: TextStyle(
    //     fontSize: 12.sp,
    //     color: ColorManager.black.withValues(alpha: 0.60 ),

    //   ),
    // ),
    textTheme: TextTheme(
      titleLarge: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: ColorManager.black,
        fontFamily: 'NotoSans',
        fontFamilyFallback: const ['SegoeUI', 'sans-serif'],
      ),
      bodyLarge: TextStyle(
        fontSize: 16.sp,
        color: ColorManager.black,
        fontFamily: 'NotoSans',
        fontFamilyFallback: const ['SegoeUI', 'sans-serif'],
      ),
      bodyMedium: TextStyle(
        fontSize: 14.sp,
        color: ColorManager.black,
        fontFamily: 'NotoSans',
        fontFamilyFallback: const ['SegoeUI', 'sans-serif'],
      ),
      bodySmall: TextStyle(
        fontSize: 12.sp,
        color: ColorManager.black.withValues(alpha: 0.60),
        fontFamily: 'NotoSans',
        fontFamilyFallback: const ['SegoeUI', 'sans-serif'],
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorManager.grayLight.withValues(alpha: 0.7),
      enabledBorder: OutlineInputBorder(
        borderRadius: 30.radius,
        borderSide: const BorderSide(
          width: 1.5,
          color: ColorManager.transparent,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: 30.radius,
        borderSide: const BorderSide(
          width: 1.5,
          color: ColorManager.transparent,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: 30.radius,
        borderSide: BorderSide(
          width: 1.5,
          color: ColorManager.grayLight.withValues(alpha: 0.7),
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: 30.radius,
        borderSide: const BorderSide(
          color: ColorManager.redAccount,
          width: 1.5,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: ColorManager.grey,
      thickness: 1.0,
    ),
    checkboxTheme: CheckboxThemeData(
      side: BorderSide.none,
      fillColor: const WidgetStatePropertyAll(ColorManager.checkBoxColor),
      checkColor: const WidgetStatePropertyAll(
        ColorManager.black,
      ),
      shape: RoundedRectangleBorder(
        side: BorderSide.none,
        borderRadius: 10.5.radius,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}
