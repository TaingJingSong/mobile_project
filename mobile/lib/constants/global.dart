
import 'package:edu_management/register.dart';

class GlobalOverlay {
  GlobalOverlay._internal();

  static final GlobalOverlay _globalOverlay = GlobalOverlay._internal();
  static GlobalOverlay get instance => _globalOverlay;

  final OverlayPortalController loader = OverlayPortalController(); 

  void showLoader() => WidgetsBinding.instance.addPostFrameCallback((_) {
    Logger.log(name: '$runtimeType', 'Loading Overlay Showed');
    if (!loader.isShowing) loader.show(); 
  }); 
  void hideLoader() => WidgetsBinding.instance.addPostFrameCallback((_) {
    Logger.log(name: '$runtimeType', 'Loading Overlay Hidden');
    if (loader.isShowing) loader.hide();
  }); 
}

class GlobalKeySingleton extends CoreViewModel {
  static final GlobalKeySingleton _globalKeySingleton =
      GlobalKeySingleton._internal();

  GlobalKeySingleton._internal();

  static GlobalKeySingleton get instance => _globalKeySingleton;
  final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> homeNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> classNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> assigmentnNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> profileNavigatorKey = GlobalKey<NavigatorState>();
}

class GlobalUserSingleton extends CoreViewModel {
  GlobalUserSingleton._internal();

  static final GlobalUserSingleton _globalUserSingleton = GlobalUserSingleton._internal();
  static GlobalUserSingleton get instance => _globalUserSingleton;

  UserModel? _user;

  UserModel? get user => _user;
  set user(UserModel? data) {
    _user = data;
    notifyListeners();
  }
}

class LangSingleton extends CoreViewModel {
  static final LangSingleton _instance = LangSingleton._internal();

  LangSingleton._internal();

  static LangSingleton get instance => _instance;

  var language = Language();
  var _langCode = 'en';
  String get langCode {
    if (_langCode == 'kh') return 'km';
    return _langCode;
  }
  var fallbackLanguage = Language();

  void setLang({required Language data}) async {
    language = data;
    await StorageLocal.storeData('language', jsonEncode(data));
    notifyListeners();
  }

  void setLangCode({required String code}) async {
    _langCode = code;
    await StorageLocal.storeData('langCode', code); 
    notifyListeners();
  }
}

class Language {
  final bool? ok;
  final int? status;
  final String? title;
  final String? message;

  final Map<String, String>? data;
  final String? requestId;

  Language({this.ok, this.status, this.title, this.message, this.data, this.requestId});

  Language copyWith({bool? ok, int? status, String? title, String? message, Error? error, Map<String, String>? data, String? requestId}) => Language(
    ok: ok ?? this.ok,
    status: status ?? this.status,
    title: title ?? this.title,
    message: message ?? this.message,

    data: data ?? this.data,
    requestId: requestId ?? this.requestId,
  );

  factory Language.fromJson(Map<String, dynamic> json) => Language(
    ok: json["ok"],
    status: json["status"],
    title: json["title"],
    message: json["message"],
    data: Map.from(json["data"]).map((k, v) => MapEntry<String, String>(k, v)),
    requestId: json["request_id"],
  );

  Map<String, dynamic> toJson() => {
    "ok": ok,
    "status": status,
    "title": title,
    "message": message,

    "data": Map.from(data!).map((k, v) => MapEntry<String, dynamic>(k, v)),
    "request_id": requestId,
  };
}


const String fontFamily = 'Poppins';