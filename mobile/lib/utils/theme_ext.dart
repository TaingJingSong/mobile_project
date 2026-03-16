import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';

class ThemeViewModel extends CoreViewModel {
  ThemeMode _theme = ThemeMode.light;
  bool _isDarkMode = false;

  ThemeMode get theme => _theme;
  bool get isDarkMode => _isDarkMode;

  Future<bool> loadTheme() async {
    final isDark = await StorageLocal.getDataBool('isDark');
    _isDarkMode = isDark ?? false;
    _theme = isDark == true ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    return isDark ?? false;
  }

  Future<void> toggleTheme(ThemeMode theme) async {
    _theme = theme;
    _isDarkMode = theme == ThemeMode.dark ? true : false;
    await StorageLocal.storeDataBool(
      'isDark',
      theme == ThemeMode.dark ? true : false,
    );
    notifyListeners();
  }
}

extension AppColorsExt on BuildContext {
  Color get scaffoldBackgroundColor => Theme.of(this).scaffoldBackgroundColor;

  Brightness get brightness => Theme.brightnessOf(this);

  Color get secondaryContainer => Theme.of(this).colorScheme.secondaryContainer;

  Color get tertiary => Theme.of(this).colorScheme.tertiary;

  Color get tertiaryContainer => Theme.of(this).colorScheme.tertiaryContainer;

  Color get tertiaryFixed => Theme.of(this).colorScheme.tertiaryFixed;

  Color get tertiaryFixedDim => Theme.of(this).colorScheme.tertiaryFixedDim;

  Color get homeBackground => Theme.of(this).brightness == Brightness.light
      ? AppColor.homeBackground
      : AppColor.blackColor;

  Color get disabledColor => AppColor.disableColor;

  Future<bool> loadTheme() async {
    return await read<ThemeViewModel>().loadTheme();
  }

  Future<void> toggleTheme(ThemeMode theme) async {
    await read<ThemeViewModel>().toggleTheme(theme);
  }

  bool get isDarkMode => read<ThemeViewModel>().isDarkMode;

  ThemeMode get themeMode => watch<ThemeViewModel>().theme;

  void customGo(String path, {Object? extra}) {
    // if (!isPathExisted(this, path)) {
    //   Helper.confirmDialog(
    //     this, 
    //     title: TranslationKey.underConstructionTitle.tr(this), 
    //     description: '${TranslationKey.underConstructionDescription.tr(this)}\n${TranslationKey.underConstructionDescription2.tr(this)}', 
    //     showLeftButton: false,
    //     rightButton: TranslationKey.goBack.tr(this), 
    //     centerDesc: true,
    //     centerTitle: true,
    //     icon: SvgPicture.asset(AppImage.underConstruction),
    //     // icon: Image.asset(AppImage.featureNotAvailable),
    //     showIcon: true, 
    //   );
    //   return;
    // }

    go(path, extra: extra);
  }

  Future<T?> customPush<T extends Object?>(String path, {Object? extra}) async {
    // if (!isPathExisted(this, path)) {
    //   await Helper.confirmDialog(
    //     this, 
    //     title: TranslationKey.underConstructionTitle.tr(this), 
    //     description: '${TranslationKey.underConstructionDescription.tr(this)}\n${TranslationKey.underConstructionDescription2.tr(this)}', 
    //     showLeftButton: false,
    //     rightButton: TranslationKey.goBack.tr(this), 
    //     centerDesc: true,
    //     centerTitle: true, 
    //     icon: SvgPicture.asset(AppImage.underConstruction),
    //     // icon: Image.asset(AppImage.featureNotAvailable),
    //     showIcon: true, 
    //   );
    //   return null;
    // }

    return await push(path, extra: extra);
  }
}