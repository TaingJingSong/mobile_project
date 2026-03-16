import 'package:edu_management/register.dart';

class Helper {
  static Color geColors(String label) {
    return switch (label) {
      'Due Tomorrow' => AppColor.secondaryColor, 
      'Submmited' => AppColor.green,
      _ => AppColor.primaryColor,
    };
  }
}

class AppInfo {
  AppInfo._(); 
  
  static Future<PackageInfo> get info => PackageInfo.fromPlatform();

  static Future<String> get appVersion => info.then((value) => value.version);
  static Future<String> get appBuild => info.then((value) => value.buildNumber);
  static Future<String> get fullVersion => info.then((value) => '${value.version} (${value.buildNumber})'); 
}