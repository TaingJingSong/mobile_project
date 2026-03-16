import 'package:edu_management/register.dart';

abstract class AppTheme {
  static ThemeData lightTheme = ThemeData(
    fontFamily: fontFamily,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColor.homeBackground,
    // bottomAppBarTheme: const BottomAppBarTheme(color: AppColor.disableColor),
    disabledColor: AppColor.disableColor,
    colorScheme: const ColorScheme.light(
      secondaryContainer: AppColor.whiteColor,
      tertiary: AppColor.blackOlive,
      tertiaryContainer: AppColor.taupleGray,
      tertiaryFixed: AppColor.barColor,
      tertiaryFixedDim: AppColor.darkLiver,
    ),
    checkboxTheme: const CheckboxThemeData(
      checkColor: WidgetStatePropertyAll(AppColor.whiteColor),
      side: BorderSide(width: 0.5),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColor.whiteColor,
      todayBackgroundColor: WidgetStatePropertyAll(AppColor.primaryColor.withValues(alpha: 0.3)),
      todayForegroundColor: const WidgetStatePropertyAll(AppColor.blackOlive),
      dayBackgroundColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColor.primaryColor;
        }
        return AppColor.whiteColor;
      }),
      todayBorder: BorderSide.none,
      cancelButtonStyle: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.grey[300]),
        foregroundColor: const WidgetStatePropertyAll(Colors.black),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColor.primaryColor),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(width: 0.5)),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(width: 0.5)),
      ),
      dividerColor: AppColor.americanSilver,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    timePickerTheme: TimePickerThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      dialHandColor: AppColor.primaryColor, // Dial hand color
      dialBackgroundColor: Colors.grey[200], // Background of the dial
      entryModeIconColor: Colors.blueAccent, // Icon color for switching input mode
      inputDecorationTheme: const InputDecorationTheme(
        filled: true, 
        focusColor: AppColor.primaryColor,
        fillColor: AppColor.primaryColor,
        activeIndicatorBorder: BorderSide.none,
        // border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        // enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        // focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
      hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      dayPeriodShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      cancelButtonStyle: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.grey[300]),
        foregroundColor: const WidgetStatePropertyAll(Colors.black),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColor.primaryColor),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return AppColor.primaryColor;
        }
        return AppColor.greyColor;
      }),
    ),
    tabBarTheme: const TabBarThemeData(
      textScaler: TextScaler.linear(0.9)
    ),
  );

  static ThemeData darkTheme = ThemeData(
    fontFamily: fontFamily,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColor.blackColor,
    // bottomAppBarTheme: const BottomAppBarTheme(color: AppColor.americanSilver),
    disabledColor: AppColor.disableColor,
    colorScheme: ColorScheme.dark(
      secondaryContainer: const Color(0xFF4A4A4A).withValues(alpha: 0.4),
      tertiary: AppColor.whiteColor,
      tertiaryContainer: AppColor.platinum,
      tertiaryFixed: AppColor.americanSilver,
      tertiaryFixedDim: AppColor.platinum,
    ),
    checkboxTheme: const CheckboxThemeData(
      checkColor: WidgetStatePropertyAll(AppColor.whiteColor),
    ),
    datePickerTheme: DatePickerThemeData(
      todayBackgroundColor: WidgetStatePropertyAll(AppColor.primaryColor.withValues(alpha: 0.3)),
      todayForegroundColor: const WidgetStatePropertyAll(AppColor.whiteColor),
      dayBackgroundColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColor.primaryColor;
        }
        return AppColor.barColor;
      }),
      cancelButtonStyle: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      confirmButtonStyle: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(width: 0.5)),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(width: 0.5)),
      ),
      dividerColor: AppColor.americanSilver,
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return AppColor.primaryColor;
        }
        return AppColor.greyColor;
      }),
    ),
  );
}
